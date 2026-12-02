part of 'login_bloc.dart';

sealed class LoginEvent {}

final class Login extends LoginEvent {}
final class ToRegister extends LoginEvent {}
final class ToMain extends LoginEvent {}
final class Google extends LoginEvent {}
final class Facebook extends LoginEvent {}