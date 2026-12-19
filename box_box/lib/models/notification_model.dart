class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String? imageUrl;
  final String? navigationRoute;
  final String type;
  final DateTime createdAt;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.imageUrl,
    this.navigationRoute,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['_id'] ?? json['id'] ?? '') as String,
      title: (json['title'] ?? 'Notification') as String,
      body: (json['body'] ?? '') as String,
      imageUrl: json['imageUrl'] as String?,
      navigationRoute: json['navigationRoute'] as String?,
      type: (json['type'] ?? 'general') as String,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'body': body,
      'imageUrl': imageUrl,
      'navigationRoute': navigationRoute,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }
}
