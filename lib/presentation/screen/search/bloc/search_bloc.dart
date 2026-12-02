import 'package:bloc/bloc.dart';
import 'package:book/data/local/repository.dart';
import 'package:book/data/model/book_data.dart';
import 'package:book/data/repository/book_repository.dart';
import 'package:book/data/repository/impl/book_repository_impl.dart';

part 'search_event.dart';
part 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc() : super(SearchState()) {
    final BookRepository bookRepository = BookRepositoryImpl.getInstance();

    on<OnChanged>((event, emit) {
      emit(state.copyWith(books: Repository.books.where((element) => element.name.contains(event.query)).toList()));
    });

    on<Init>((event, emit) {
      emit(state.copyWith(history: bookRepository.getHistory()));
    });

    on<Book>((event, emit) async {
      bookRepository.addHistory(event.query);
      emit(state.copyWith(
        history: bookRepository.getHistory(),
        toBook: event.book
      ));
    });

    on<ReSearch>((event, emit) async {
      emit(state.copyWith(
        query: event.query,
        books: Repository.books.where((element) => element.name.contains(event.query)).toList()
      ));
    });
  }
}
