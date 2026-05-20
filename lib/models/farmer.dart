class Farmer {
  final int? id;
  final String username;
  final String? phone;
  final String pin;
  final String createdAt;

  Farmer({
    this.id,
    required this.username,
    this.phone,
    required this.pin,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'username': username,
      'phone': phone,
      'pin': pin,
      'created_at': createdAt,
    };
    if (id != null) {
      map['id'] = id!;
    }
    return map;
  }

  factory Farmer.fromMap(Map<String, dynamic> map) {
    return Farmer(
      id: map['id'],
      username: map['username'],
      phone: map['phone'],
      pin: map['pin'],
      createdAt: map['created_at'],
    );
  }
}
