import 'package:book/data/local/app_pref.dart';
import 'package:book/data/model/book_data.dart';

import 'package:book/data/model/result.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../local/hive_helper.dart';
import '../book_repository.dart';

class BookRepositoryImpl extends BookRepository {
  BookRepositoryImpl._();

  final _supabase = Supabase.instance.client;
  final HiveHelper _hiveHelper = HiveHelper.getInstance();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AppPref _appPref = AppPref.getInstance();
  static BookRepositoryImpl? _instance;

  static BookRepository getInstance() {
    return _instance ??= BookRepositoryImpl._();
  }

  @override
  Future<Result<List<BookData>>> getBooks() => runCatching<List<BookData>>(() async {
    final response = await _supabase
        .from('materials')
        .select();

    final books = (response as List).map((json) => BookData.fromJson(json)).toList();
    return Success(books);
  });

  @override
  List<String> getHistory() {
    return _hiveHelper.getAllHistory();
  }

  @override
  Future<void> addHistory(String query) {
    return _hiveHelper.addHistory(query);
  }

  @override
  Future<void> addMarkBook(BookData book) => runCatching<void>(() async {
    await _firestore.collection(_users)
        .doc(_appPref.currentUserId)
        .collection(_mark)
        .doc(book.id.toString())
        .set(book.toJson());
    return Success(null);
  });

  @override
  Future<void> removeMarkBook(BookData book) => runCatching<void>(() async {
    await _firestore.collection(_users)
        .doc(_appPref.currentUserId)
        .collection(_mark)
        .doc(book.id.toString())
        .delete();
    return Success(null);
  });

  @override
  Future<void> addRecentBook(BookData book) => runCatching<void>(() async {
    final recentCollection = _firestore
        .collection(_users)
        .doc(_appPref.currentUserId)
        .collection(_recent);

    final lastDoc = await recentCollection
        .orderBy('updatedAt', descending: true)
        .limit(1)
        .get();

    if (lastDoc.docs.isNotEmpty && lastDoc.docs.first.id == book.id.toString()) {
      return Success(null);
    }

    final data = {
      ...book.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await recentCollection
        .doc(book.id.toString())
        .set(data, SetOptions(merge: true));

    return Success(null);
  });

  @override
  Stream<List<BookData>> getRecentBooksStream() {
    return _firestore
        .collection(_users)
        .doc(_appPref.currentUserId)
        .collection(_recent)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BookData.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Stream<List<BookData>> getMarkBooksStream() {
    return _firestore.collection(_users)
        .doc(_appPref.currentUserId)
        .collection(_mark)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => BookData.fromJson(doc.data())).toList();
    });
  }

  @override
  Future<bool> isSaved(BookData book) async {
    try {
      return await _firestore.collection(_users)
          .doc(_appPref.currentUserId)
          .collection(_mark)
          .doc(book.id.toString())
          .get()
          .then((value) => value.exists);
    } catch (e) {
      return false;
    }
  }

  static const _mark = 'mark';
  static const _recent = 'recent';
  static const _users = 'users';
}