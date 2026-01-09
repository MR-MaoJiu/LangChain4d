/// 嵌入向量
class Embedding {
  /// 向量值
  final List<double> values;

  /// 元数据
  final Map<String, dynamic> metadata;

  /// 创建嵌入向量
  const Embedding({
    required this.values,
    this.metadata = const {},
  });

  /// 向量维度
  int get dimension => values.length;

  /// 从列表创建
  factory Embedding.fromList(List<double> values, {Map<String, dynamic>? metadata}) {
    return Embedding(
      values: values,
      metadata: metadata ?? const {},
    );
  }

  /// 从 JSON 创建
  factory Embedding.fromJson(Map<String, dynamic> json) {
    return Embedding(
      values: (json['values'] as List).map((e) => (e as num).toDouble()).toList(),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      'values': values,
      'metadata': metadata,
    };
  }

  /// 计算余弦相似度
  double cosineSimilarity(Embedding other) {
    if (dimension != other.dimension) {
      throw ArgumentError('Embeddings must have the same dimension');
    }

    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;

    for (int i = 0; i < dimension; i++) {
      dotProduct += values[i] * other.values[i];
      normA += values[i] * values[i];
      normB += other.values[i] * other.values[i];
    }

    if (normA == 0.0 || normB == 0.0) {
      return 0.0;
    }

    return dotProduct / (normA.sqrt() * normB.sqrt());
  }

  /// 计算欧氏距离
  double euclideanDistance(Embedding other) {
    if (dimension != other.dimension) {
      throw ArgumentError('Embeddings must have the same dimension');
    }

    double sum = 0.0;
    for (int i = 0; i < dimension; i++) {
      final diff = values[i] - other.values[i];
      sum += diff * diff;
    }

    return sum.sqrt();
  }

  @override
  String toString() => 'Embedding(dimension: $dimension)';
}

extension DoubleExtension on double {
  double sqrt() {
    if (this < 0) return 0.0;
    if (this == 0.0) return 0.0;
    double x = this;
    double y = (x + 1) / 2;
    while (y < x) {
      x = y;
      y = (x + this / x) / 2;
    }
    return x;
  }
}
