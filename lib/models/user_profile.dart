class UserProfile {
  final String name;
  final String email;
  final String phone;
  final List<String> savedAddresses;
  final int defaultAddressIndex;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.savedAddresses,
    this.defaultAddressIndex = 0,
  });

  factory UserProfile.demo() => const UserProfile(
        name: 'Ananya Sharma',
        email: 'ananya.sharma@glowbeauty.in',
        phone: '+91 98765 43210',
        savedAddresses: [
          '402, Roseate Residency, Bandra West, Mumbai 400050',
          '18, Blossom Enclave, Indiranagar, Bengaluru 560038',
        ],
        defaultAddressIndex: 0,
      );

  String get activeAddress {
    if (savedAddresses.isEmpty) return 'No address saved';
    final idx = defaultAddressIndex.clamp(0, savedAddresses.length - 1);
    return savedAddresses[idx];
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    List<String>? savedAddresses,
    int? defaultAddressIndex,
  }) =>
      UserProfile(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        savedAddresses: savedAddresses ?? this.savedAddresses,
        defaultAddressIndex: defaultAddressIndex ?? this.defaultAddressIndex,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'savedAddresses': savedAddresses,
        'defaultAddressIndex': defaultAddressIndex,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final addresses = (json['savedAddresses'] as List? ?? [])
        .map((e) => e.toString())
        .toList();
    return UserProfile(
      name: (json['name'] ?? 'Ananya Sharma').toString(),
      email: (json['email'] ?? 'ananya.sharma@glowbeauty.in').toString(),
      phone: (json['phone'] ?? '+91 98765 43210').toString(),
      savedAddresses:
          addresses.isEmpty ? UserProfile.demo().savedAddresses : addresses,
      defaultAddressIndex:
          ((json['defaultAddressIndex'] ?? 0) as num).toInt(),
    );
  }
}
