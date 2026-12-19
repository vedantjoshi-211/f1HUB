class NewsModel {
  final String id;
  final String title;
  final String summary;
  final String body;
  final String? imageUrl;
  final String category;
  final String? author;
  final DateTime createdAt;

  NewsModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    this.imageUrl,
    required this.category,
    this.author,
    required this.createdAt,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      id: (json['_id'] ?? json['id'] ?? '') as String,
      title: (json['title'] ?? 'F1 Update') as String,
      summary: (json['summary'] ?? '') as String,
      body: (json['body'] ?? '') as String,
      imageUrl: json['imageUrl'] as String?,
      category: (json['category'] ?? 'General') as String,
      author: json['author'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
