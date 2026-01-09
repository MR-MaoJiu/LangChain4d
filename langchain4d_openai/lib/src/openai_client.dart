import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:langchain4d_core/langchain4d_core.dart' show APIException;

/// OpenAI API 客户端
class OpenAIClient {
  /// API 密钥
  final String apiKey;

  /// 基础 URL
  final String baseUrl;

  /// HTTP 客户端
  final http.Client client;

  /// 超时时间（秒）
  final int timeoutSeconds;

  /// 创建 OpenAI 客户端
  OpenAIClient({
    required this.apiKey,
    String? baseUrl,
    http.Client? client,
    this.timeoutSeconds = 60,
  })  : baseUrl = baseUrl ?? 'https://api.openai.com/v1',
        client = client ?? http.Client();

  /// 发送请求
  Future<Map<String, dynamic>> _request(
    String method,
    String endpoint,
    Map<String, dynamic>? body,
  ) async {
    final uri = Uri.parse('$baseUrl/$endpoint');
    final headers = {
      'Authorization': 'Bearer $apiKey',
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
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        final errorBody = jsonDecode(response.body) as Map<String, dynamic>;
        throw APIException(
          errorBody['error']?['message'] as String? ?? 'API request failed',
          response.statusCode,
        );
      }
    } on APIException {
      rethrow;
    } catch (e) {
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
      'Authorization': 'Bearer $apiKey',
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
          if (chunk.startsWith('data: ')) {
            final data = chunk.substring(6);
            if (data == '[DONE]') break;
            try {
              jsonDecode(data) as Map<String, dynamic>;
              yield data;
            } catch (_) {
              // 忽略解析错误
            }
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

  /// 聊天完成
  Future<Map<String, dynamic>> chatCompletion(
    Map<String, dynamic> body,
  ) async {
    return await _request('POST', 'chat/completions', body);
  }

  /// 流式聊天完成
  Stream<String> chatCompletionStream(
    Map<String, dynamic> body,
  ) {
    body['stream'] = true;
    return _requestStream('chat/completions', body);
  }

  /// 嵌入
  Future<Map<String, dynamic>> embeddings(
    Map<String, dynamic> body,
  ) async {
    return await _request('POST', 'embeddings', body);
  }

  /// 关闭客户端
  void close() {
    client.close();
  }
}
