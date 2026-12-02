import 'package:bloc/bloc.dart';
import 'package:book/data/model/user_data.dart';
import 'package:flutter/cupertino.dart';

import '../../../../data/model/result.dart';
import '../../../../data/repository/impl/user_repository_impl.dart';
import '../../../../data/repository/user_repository.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc() : super(RegisterState()) {
    final UserRepository userRepository = UserRepositoryImpl.getInstance();

    on<Register>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      final result = await userRepository.registerWithEmail(
          email: state.emailController.text.trim(),
          password: state.passwordController.text.trim(),
          confirmPassword: state.confirmPasswordController.text.trim());
      switch (result) {
        case Success():
          emit(state.copyWith(toMain: true));
          break;
        case Error(message: final message):
          emit(state.copyWith(errorMessage: message));
          break;
      }
    });

    on<ToLogin>((event, emit) {
      emit(state.copyWith(toLogin: true));
    });

    on<ToMain>((event, emit) {
      emit(state.copyWith(toMain: true));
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
