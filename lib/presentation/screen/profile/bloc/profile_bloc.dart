import 'package:bloc/bloc.dart';
import 'package:book/data/model/user_data.dart';
import 'package:book/data/repository/impl/user_repository_impl.dart';
import 'package:book/data/repository/user_repository.dart';

import '../../../../data/model/result.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserRepository userRepository = UserRepositoryImpl.getInstance();

  ProfileBloc() : super(ProfileState()) {

    on<Init>((event, emit) async {
      final result = await userRepository.getCurrentUser();
      switch (result) {
        case Success(data: final userData):
          emit(ProfileState(userData: userData));
          break;
        case Error(message: final _):
          break;
      }
    });

    on<IsLogout>((event, emit) {
      emit(state.copyWith(showLogoutDialog: true));
    });

    on<Logout>((event, emit) async {
      final result = await userRepository.signOut();
      switch (result) {
        case Success(data: final _):
          emit(state.copyWith(toRegister: true));
          break;
        case Error(message: final message):
          emit(state.copyWith(errorMessage: message));
          break;
      }
    });
  }
}
