class AppUser {
  final String id;
  final String username;
  final String phone;
  final String address;
  final bool isGuest;

  AppUser({
    required this.id,
    required this.username,
    required this.phone,
    required this.address,
    required this.isGuest,
  });

  factory AppUser.guest(String id) {
    return AppUser(
      id: id,
      username: 'Guest',
      phone: '',
      address: '',
      isGuest: true,
    );
  }

  factory AppUser.fromFirestore(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      username: data['username'] ?? 'User',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      isGuest: false,
    );
  }

  AppUser copyWith({
    String? username,
    String? phone,
    String? address,
    bool? isGuest,
  }) {
    return AppUser(
      id: id,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}
