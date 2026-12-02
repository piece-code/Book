part of 'home_bloc.dart';

class HomeState {
  final List<BookData> release;
  final List<BookData> featured;
  final bool isLoading;
  final String? errorMessage;
  final BookData? toBook;

  HomeState({
    this.release = const [],
    this.featured = const [],
    this.isLoading = false,
    this.errorMessage,
    this.toBook,
  });

  HomeState copyWith({
    List<BookData>? release,
    List<BookData>? featured,
    bool? isLoading,
    String? errorMessage,
    BookData? toBook,
  }) {
    return HomeState(
      release: release ?? this.release,
      featured: featured ?? this.featured,
      isLoading: isLoading ?? false,
      errorMessage: errorMessage,
      toBook: toBook,
    );
  }
}