class ProfileState {
  final String username;
  final String email;
  final String imagePath;

  ProfileState({this.username = '', this.email = '', this.imagePath = ''});

  ProfileState copyWith({String? username, String? email, String? imagePath}) {
    return ProfileState(
      username: username ?? this.username,
      email: email ?? this.email,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
