part of 'profile_bloc.dart';

sealed class ProfileEvent {}

class Init extends ProfileEvent {}
class IsLogout extends ProfileEvent {}
class Logout extends ProfileEvent {}
