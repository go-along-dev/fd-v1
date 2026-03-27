class UserModel {
  final String id;
  final String name;
  final String profession;
  final String city;
  final String phone;
  final int age;
  final double rating;
  final bool isVerified;
  final String? profilePicture;
  final String role;

  const UserModel({
    required this.id,
    required this.name,
    required this.profession,
    required this.city,
    required this.phone,
    required this.age,
    required this.rating,
    this.isVerified = false,
    this.profilePicture,
    this.role = 'passenger',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    return UserModel(
      id: data['id']?.toString() ?? '',
      name: data['full_name'] ?? data['name'] ?? '',
      profession: data['profession'] ?? '',
      city: data['city'] ?? '',
      phone: data['phone_number'] ?? data['phone'] ?? '',
      age: data['age'] ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      isVerified: data['is_verified'] ?? false,
      profilePicture: data['profile_picture'],
      role: data['role'] ?? 'passenger',
    );
  }
}
