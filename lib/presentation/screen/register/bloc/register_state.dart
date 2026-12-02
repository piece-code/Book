part of 'register_bloc.dart';

class RegisterState {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final String errorMessage;
  final bool toLogin;
  final bool toMain;
  final bool isLoading;

  RegisterState({
    TextEditingController? usernameController,
    TextEditingController? passwordController,
    TextEditingController? confirmPasswordController,
    this.errorMessage = '',
    this.toLogin = false,
    this.toMain = false,
    this.isLoading = false,
  })  : emailController = usernameController ?? TextEditingController(),
        passwordController = passwordController ?? TextEditingController(),
        confirmPasswordController = confirmPasswordController ?? TextEditingController();

  RegisterState copyWith({
    TextEditingController? usernameController,
    TextEditingController? passwordController,
    TextEditingController? confirmPasswordController,
    String? errorMessage,
    bool? toLogin,
    bool? toMain,
    bool? isLoading,
  }) {
    return RegisterState(
      usernameController: usernameController ?? emailController,
      passwordController: passwordController ?? this.passwordController,
      confirmPasswordController: confirmPasswordController ?? this.confirmPasswordController,
      errorMessage: errorMessage ?? this.errorMessage,
      toLogin: toLogin ?? false,
      toMain: toMain ?? false,
      isLoading: isLoading ?? false,
    );
  }
}
