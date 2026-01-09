import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:langchain4d_core/langchain4d_core.dart' show APIException;

/// Ollama API 客户端
class OllamaClient {
  /// 基础 URL
  final String baseUrl;

  /// HTTP 客户端
  final http.Client client;

  /// 超时时间（秒）
  final int timeoutSeconds;

  /// 创建 Ollama 客户端
  OllamaClient({
    required this.baseUrl,
    http.Client? client,
    this.timeoutSeconds = 120,
  }) : client = client ?? http.Client();

  /// 发送请求
  Future<Map<String, dynamic>> _request(
    String method,
    String endpoint,
    Map<String, dynamic>? body,
  ) async {
    final uri = Uri.parse('$baseUrl/$endpoint');
    final headers = {
      'Content-Type': 'application/json',
    };

    http.Response response;
    try {
      if (method == 'GET') {
        response = await client
            .get(uri, headers: headers)
            .timeout(Duration(seconds: timeoutSeconds));
      } else if (method == 'POST') {
        response = await client
            .post(
              uri,
              headers: headers,
              body: body != null ? jsonEncode(body) : null,
            )
            .timeout(Duration(seconds: timeoutSeconds));
      } else {
        throw ArgumentError('Unsupported HTTP method: $method');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          // 清理响应体，移除可能的尾随字符
          var body = response.body.trim();
          // 移除可能的尾随 % 或其他字符
          while (body.isNotEmpty && !body.endsWith('}')) {
            body = body.substring(0, body.length - 1);
          }
          return jsonDecode(body) as Map<String, dynamic>;
        } catch (e) {
          // 如果响应不是有效的 JSON，提供更详细的错误信息
          final bodyPreview = response.body.length > 500 
              ? '${response.body.substring(0, 500)}...' 
              : response.body;
          throw APIException(
            'Invalid JSON response: $e\nResponse body: $bodyPreview',
            response.statusCode,
          );
        }
      } else {
        try {
          final errorBody = jsonDecode(response.body.trim()) as Map<String, dynamic>;
          throw APIException(
            errorBody['error']?['message'] as String? ?? 'API request failed',
            response.statusCode,
          );
        } catch (_) {
          throw APIException(
            'API request failed with status ${response.statusCode}: ${response.body}',
            response.statusCode,
          );
        }
      }
    } on APIException {
      rethrow;
    } catch (e) {
      if (e is APIException) rethrow;
      throw APIException('Network error: $e');
    }
  }

  /// 流式请求
  Stream<String> _requestStream(
    String endpoint,
    Map<String, dynamic> body,
  ) async* {
    final uri = Uri.parse('$baseUrl/$endpoint');
    final headers = {
      'Content-Type': 'application/json',
    };

    try {
      final request = http.Request('POST', uri);
      request.headers.addAll(headers);
      request.body = jsonEncode(body);

      final streamedResponse = await client
          .send(request)
          .timeout(Duration(seconds: timeoutSeconds));

      if (streamedResponse.statusCode >= 200 &&
          streamedResponse.statusCode < 300) {
        await for (final chunk in streamedResponse.stream
            .transform(utf8.decoder)
            .transform(const LineSplitter())) {
          if (chunk.isEmpty) continue;
          try {
            jsonDecode(chunk) as Map<String, dynamic>;
            yield chunk;
          } catch (_) {
            // 忽略解析错误
          }
        }
      } else {
        final response = await http.Response.fromStream(streamedResponse);
        final errorBody = jsonDecode(response.body) as Map<String, dynamic>;
        throw APIException(
          errorBody['error']?['message'] as String? ?? 'API request failed',
          streamedResponse.statusCode,
        );
      }
    } on APIException {
      rethrow;
    } catch (e) {
      throw APIException('Network error: $e');
    }
  }

  /// 生成聊天完成
  Future<Map<String, dynamic>> chatCompletion(
    Map<String, dynamic> body,
  ) async {
    return await _request('POST', 'api/chat', body);
  }

  /// 流式聊天完成
  Stream<String> chatCompletionStream(
    Map<String, dynamic> body,
  ) {
    body['stream'] = true;
    return _requestStream('api/chat', body);
  }

  /// 生成嵌入
  Future<Map<String, dynamic>> embeddings(
    Map<String, dynamic> body,
  ) async {
    return await _request('POST', 'api/embeddings', body);
  }

  /// 关闭客户端
  void close() {
    client.close();
  }
}
