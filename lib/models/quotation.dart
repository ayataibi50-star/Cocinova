class Quotation {
  const Quotation({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.status,
    required this.date,
    this.summary,
    this.amountLabel,
    this.ownerEmail,
  });

  final String id;
  final String projectId;
  final String projectName;
  final String status;
  final String date;
  final String? summary;
  final String? amountLabel;

  /// Client concerned. `null` = shared demo sample.
  final String? ownerEmail;

  Map<String, dynamic> toMap() => {
        'id': id,
        'projectId': projectId,
        'projectName': projectName,
        'status': status,
        'date': date,
        'summary': summary,
        'amountLabel': amountLabel,
        'ownerEmail': ownerEmail,
      };

  factory Quotation.fromMap(Map<String, dynamic> map) => Quotation(
        id: map['id']?.toString() ?? '',
        projectId: map['projectId']?.toString() ?? '',
        projectName: map['projectName']?.toString() ?? '',
        status: map['status']?.toString() ?? 'En préparation',
        date: map['date']?.toString() ?? '',
        summary: map['summary']?.toString(),
        amountLabel: map['amountLabel']?.toString(),
        ownerEmail: map['ownerEmail']?.toString(),
      );
}
