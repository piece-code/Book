import 'package:bloc/bloc.dart';
import 'package:book/data/model/book_data.dart';

import '../../../../data/repository/book_repository.dart';
import '../../../../data/repository/impl/book_repository_impl.dart';

part 'library_event.dart';
part 'library_state.dart';

class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  LibraryBloc() : super(LibraryState()) {
    final BookRepository bookRepository = BookRepositoryImpl.getInstance();

    on<Init>((event, emit) async {
      emit(state.copyWith(
        recent: bookRepository.getRecentBooksStream(),
        mark: bookRepository.getMarkBooksStream()
      ));
    });

    on<Book>((event, emit) async {
      emit(state.copyWith(toBook: event.book));
    });
  }
}
