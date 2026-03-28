abstract class LoginEvent {}

class StartLogin extends LoginEvent {
  final String username;
  final String email;
  final String password;

  StartLogin(this.username, this.email, this.password);
}

class StartLogout extends LoginEvent {}
