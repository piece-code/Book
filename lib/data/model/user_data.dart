class UserData {
  final String id;
  final String displayName;
  final String email;
  final String photoURL;

  UserData({
    required this.id,
    required this.displayName,
    required this.email,
    required this.photoURL,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) || other is UserData && other.id == id;
  }
}
