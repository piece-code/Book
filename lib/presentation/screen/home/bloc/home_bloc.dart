import 'package:bloc/bloc.dart';
import 'package:book/data/local/repository.dart';
import 'package:flutter/cupertino.dart';

import '../../../../data/model/book_data.dart';
import '../../../../data/model/result.dart';
import '../../../../data/repository/book_repository.dart';
import '../../../../data/repository/impl/book_repository_impl.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final BookRepository _bookRepository = BookRepositoryImpl.getInstance();

  HomeBloc() : super(HomeState()) {

    on<Book>((event, emit) {
      emit(state.copyWith(toBook: event.data));
    });

    on<Menu>((event, emit) {
      debugPrint('menu');
    });

    on<Init>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      Result<List<BookData>> result = await _bookRepository.getBooks();
      switch (result) {
        case Success(data: final list):
          Repository.books.addAll(list);
          emit(state.copyWith(
            featured: list,
            release: [...list]..shuffle(),
          ));
          break;
        case Error(message: final message):
          emit(state.copyWith(errorMessage: message));
          break;
      }
    });
  }
}
