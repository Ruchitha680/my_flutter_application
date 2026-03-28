import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileState());
  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    emit(
      ProfileState(
        username: prefs.getString('username') ?? '',
        email: prefs.getString('email') ?? '',
        imagePath: prefs.getString('profile_pic') ?? '',
      ),
    );
  }

  void clearProfileData() {
    emit(ProfileState(username: '', email: '', imagePath: ''));
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_pic', image.path);
      emit(
        ProfileState(
          username: state.username,
          email: state.email,
          imagePath: image.path,
        ),
      );
    }
  }
}
