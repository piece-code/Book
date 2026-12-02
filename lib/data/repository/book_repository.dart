import 'package:book/data/model/result.dart';

import '../model/book_data.dart';

abstract class BookRepository {
  Future<Result<List<BookData>>> getBooks();

  List<String> getHistory();
  Future<void> addHistory(String query);

  Future<void> addRecentBook(BookData book);

  Future<void> addMarkBook(BookData book);

  Future<void> removeMarkBook(BookData book);

  Future<bool> isSaved(BookData book);

  Stream<List<BookData>> getRecentBooksStream();
  Stream<List<BookData>> getMarkBooksStream();
}