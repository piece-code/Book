import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../data/model/book_data.dart';

/// Butun ilova uchun yagona AudioPlayer.
///
/// Player ekranga bog'liq emas, shuning uchun ekran yopilsa yoki ilovadan
/// chiqilsa ham audio davom etadi va notification orqali boshqariladi.
class AudioPlayerService {
  AudioPlayerService._() {
    // Chapter davomiyliklarini yig'ib boradi ("20 minutes" ro'yxati uchun).
    player.durationStream.listen((duration) {
      final index = player.currentIndex;
      if (duration != null && index != null) {
        durations[index] = duration;
      }
    });
  }

  static final AudioPlayerService instance = AudioPlayerService._();

  final AudioPlayer player = AudioPlayer();

  /// chapter index -> davomiylik
  final Map<int, Duration> durations = {};

  BookData? _book;
  Future<void>? _loading;

  /// Audio yuklanganmi? UI (masalan, markaziy Play tugmasi) shuni tinglaydi.
  final ValueNotifier<bool> hasAudio = ValueNotifier<bool>(false);

  void _setBook(BookData? book) {
    _book = book;
    hasAudio.value = book != null;
  }

  /// Audio mavjud bo'lsa to'xtatadi yoki davom ettiradi. Mavjud bo'lmasa
  /// hech narsa qilmaydi.
  Future<void> togglePlay() async {
    if (_book == null) return;

    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero, index: 0);
      unawaited(player.play());
    } else if (player.playing) {
      await player.pause();
    } else {
      unawaited(player.play());
    }
  }

  /// Hozir yuklangan (ijro etilayotgan) kitob. Notification bosilganda
  /// qaysi kitob ekranini ochishni shundan bilamiz.
  BookData? get currentBook => _book;

  /// Kitobni yuklaydi. Yangi yuklangan bo'lsa true, shu kitob allaqachon
  /// yuklangan bo'lsa (hech narsa qilinmadi) false qaytaradi.
  Future<bool> loadBook(BookData book, {int startIndex = 0}) async {
    if (_book?.id == book.id && _loading != null) {
      await _loading;
      return false;
    }

    _setBook(book);
    durations.clear();
    _loading = _load(book, startIndex);
    await _loading;
    return true;
  }

  Future<void> _load(BookData book, int startIndex) async {
    try {
      final artUri = book.imgUrl.isEmpty ? null : Uri.tryParse(book.imgUrl);

      final sources = <AudioSource>[
        for (var i = 0; i < book.audioUrl.length; i++)
          AudioSource.uri(
            Uri.parse(book.audioUrl[i]),
            // just_audio_background uchun har bir elementda MediaItem shart.
            tag: MediaItem(
              id: '${book.id}_$i',
              album: book.name,
              title:
              'Chapter ${(i + 1).toString().padLeft(2, '0')} - ${book.name}',
              artist: book.author,
              artUri: artUri,
            ),
          ),
      ];

      await player.setAudioSources(sources, initialIndex: startIndex);
    } catch (_) {
      _setBook(null);
      _loading = null;
      rethrow;
    }
  }
}