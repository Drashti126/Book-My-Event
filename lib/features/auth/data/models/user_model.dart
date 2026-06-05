class UserModel {
  final String uid;
  final String name;
  final String email;
  final String activeRole; // User, Sponsor, Admin

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.activeRole,
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? activeRole,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      activeRole: activeRole ?? this.activeRole,
    );
  }
}
