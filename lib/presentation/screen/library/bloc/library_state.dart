part of 'library_bloc.dart';

class LibraryState {
  final Stream<List<BookData>> recent;
  final Stream<List<BookData>> mark;
  final BookData? toBook;

  LibraryState({
    this.recent = const Stream.empty(),
    this.mark = const Stream.empty(),
    this.toBook,
  });

  LibraryState copyWith({
    Stream<List<BookData>>? recent,
    Stream<List<BookData>>? mark,
    BookData? toBook,
  }) {
    return LibraryState(
      recent: recent ?? this.recent,
      mark: mark ?? this.mark,
      toBook: toBook,
    );
  }
}
