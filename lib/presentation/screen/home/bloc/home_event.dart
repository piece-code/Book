part of 'home_bloc.dart';

sealed class HomeEvent {}

class Init extends HomeEvent {}
class Book extends HomeEvent {
  final BookData data;

  Book(this.data);
}
class Menu extends HomeEvent {}