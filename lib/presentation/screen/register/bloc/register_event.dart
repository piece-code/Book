part of 'register_bloc.dart';

sealed class RegisterEvent {}

final class ToLogin extends RegisterEvent {}
final class Register extends RegisterEvent {}
final class ToMain extends RegisterEvent {}
final class Back extends RegisterEvent {}
final class Google extends RegisterEvent {}
final class Facebook extends RegisterEvent {}