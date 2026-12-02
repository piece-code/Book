import 'package:book/data/repository/user_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../data/model/result.dart';
import '../../../../data/model/user_data.dart';
import '../../../../data/repository/impl/user_repository_impl.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginState()) {
    final UserRepository userRepository = UserRepositoryImpl.getInstance();

    on<ToMain>((event, emit) {
      emit(state.copyWith(toMain: true));
    });

    on<Login>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      final result = await userRepository.signInWithEmail(
          email: state.emailController.text.trim(),
          password: state.passwordController.text.trim());
      switch (result) {
        case Success():
          emit(state.copyWith(toMain: true));
          break;
        case Error(message: final message):
          emit(state.copyWith(errorMessage: message));
          break;
      }
    });

    on<ToRegister>((event, emit) {
      emit(state.copyWith(toRegister: true));
    });

    on<Google>((event, emit) async {
      final Result<UserData> result = await userRepository.signInWithGoogle();
      switch (result) {
        case Success():
          emit(state.copyWith(toMain: true));
          break;
        case Error(message: final message):
          emit(state.copyWith(errorMessage: message));
          break;
      }
    });

    on<Facebook>((event, emit) {
    });
  }
}
