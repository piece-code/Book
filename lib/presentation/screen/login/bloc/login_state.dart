part of 'login_bloc.dart';

class LoginState {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String errorMessage;
  final bool toRegister;
  final bool toMain;
  final bool isLoading;

  LoginState({
    TextEditingController? usernameController,
    TextEditingController? passwordController,
    this.errorMessage = '',
    this.toRegister = false,
    this.toMain = false,
    this.isLoading = false,
  })  : emailController = usernameController ?? TextEditingController(),
        passwordController = passwordController ?? TextEditingController();

  LoginState copyWith({
    TextEditingController? usernameController,
    TextEditingController? passwordController,
    String? errorMessage,
    bool? toRegister,
    bool? toMain,
    bool? isLoading,
  }) {
    return LoginState(
      usernameController: usernameController ?? this.emailController,
      passwordController: passwordController ?? this.passwordController,
      errorMessage: errorMessage ?? this.errorMessage,
      toRegister: toRegister ?? false,
      toMain: toMain ?? false,
      isLoading: isLoading ?? false,
    );
  }
}
