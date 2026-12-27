class ClientProfile {
  const ClientProfile({
    required this.name,
    required this.phone,
  });

  final String name;
  final String phone;

  bool get isComplete => name.trim().isNotEmpty && phone.trim().isNotEmpty;

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
      };

  factory ClientProfile.fromMap(Map<String, dynamic> map) => ClientProfile(
        name: map['name']?.toString() ?? '',
        phone: map['phone']?.toString() ?? '',
      );
}
