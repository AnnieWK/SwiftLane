class AppNotification {
  final String id;
  final String? deliveryId;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.deliveryId,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        message: message,
        createdAt: createdAt,
        deliveryId: deliveryId,
        isRead: isRead ?? this.isRead,
      );

  factory AppNotification.fromJson(
    Map<String, dynamic> json,
    String currentUserId,
  ) {
    final readers = (json['readBy'] as List<dynamic>? ?? const []);
    return AppNotification(
      id: json['id'] as String,
      deliveryId: json['deliveryId'] as String?,
      title: json['title'] as String? ?? 'SwiftLane update',
      message: json['message'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: readers.contains(currentUserId),
    );
  }
}
