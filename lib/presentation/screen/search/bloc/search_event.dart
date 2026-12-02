part of 'search_bloc.dart';

sealed class SearchEvent {}

class Init extends SearchEvent {}
class Book extends SearchEvent {
  final BookData book;
  final String query;

  Book(this.book, this.query);
}
class ReSearch extends SearchEvent {
  final String query;

  ReSearch(this.query);
}
class OnChanged extends SearchEvent {
  final String query;

  OnChanged(this.query);
}
