part of 'search_bloc.dart';

class SearchState {
  final List<BookData> books;
  final List<String> history;
  final BookData? toBook;
  final String? query;

  SearchState({
    this.books = const [],
    this.history = const [],
    this.toBook,
    this.query,
  });

  SearchState copyWith({
    List<BookData>? books,
    List<String>? history,
    BookData? toBook,
    String? query,
  }) {
    return SearchState(
      books: books ?? this.books,
      history: history ?? this.history,
      toBook: toBook,
      query: query,
    );
  }
}
