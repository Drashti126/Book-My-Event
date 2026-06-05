class UserModel {
  final String id;
  final String email;
  final String name;
  final String role;
  final String token;
  
  // Compatibility getter for existing code that checks activeRole (Admin, User, Sponsor)
  String get activeRole {
    if (role.toUpperCase() == 'ADMIN') return 'Admin';
    if (role.toUpperCase() == 'SPONSOR') return 'Sponsor';
    return 'User';
  }

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String token) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      role: json['role'],
      token: token,
    );
  }
}
