class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final String? phone;
  final String? address;
  final String? token;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.phone,
    this.address,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profileImage'],
      phone: json['phone'],
      address: json['address'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'phone': phone,
      'address': address,
      'token': token,
    };
  }
}
