part of 'profile_bloc.dart';

class ProfileState {
  final UserData? userData;
  final bool showLogoutDialog;
  final bool toRegister;
  final String? errorMessage;

  new({
    this.userData,
    this.showLogoutDialog = false,
    this.toRegister = false,
    this.errorMessage,
  });

  ProfileState copyWith({
    UserData? userData,
    bool? showLogoutDialog,
    bool? toRegister,
    String? errorMessage,
  }) => ProfileState(
    userData: userData ?? this.userData,
    showLogoutDialog: showLogoutDialog ?? false,
    toRegister: toRegister ?? false,
    errorMessage: errorMessage,
  );
}
