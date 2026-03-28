import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(InitialState()) {
    on<StartLogin>((event, emit) async {
      emit(LoadingState());

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', event.username);
      await prefs.setString('email', event.email);
      await prefs.setString('password', event.password);
      await prefs.setBool('isLoggedIn', true);
      emit(SuccessState());
    });

    on<StartLogout>((event, emit) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      emit(LogoutState());
    });
  }
}
