part of 'library_bloc.dart';

sealed class LibraryEvent {}

class Init extends LibraryEvent {}
class Book extends LibraryEvent {
  final BookData book;

  Book(this.book);
}
