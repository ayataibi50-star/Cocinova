class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.read = false,
    this.type = 'info',
    this.ownerEmail,
  });

  final String id;
  final String title;
  final String body;
  final String date;
  final bool read;
  final String type;

  /// Recipient. `null` = shared demo sample.
  final String? ownerEmail;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        date: date,
        read: read ?? this.read,
        type: type,
        ownerEmail: ownerEmail,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'date': date,
        'read': read,
        'type': type,
        'ownerEmail': ownerEmail,
      };

  factory AppNotification.fromMap(Map<String, dynamic> map) => AppNotification(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        body: map['body']?.toString() ?? '',
        date: map['date']?.toString() ?? '',
        read: map['read'] == true,
        type: map['type']?.toString() ?? 'info',
        ownerEmail: map['ownerEmail']?.toString(),
      );
}
