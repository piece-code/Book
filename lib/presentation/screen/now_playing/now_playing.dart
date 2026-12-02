import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:book/data/local/repository.dart';
import 'package:book/data/repository/book_repository.dart';
import 'package:book/data/repository/impl/book_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../../../data/model/book_data.dart';
import '../../../util/audio_player_service.dart';
import '../../theme/colors.dart';
import '../book_reader/book_reader_screen.dart';

const Color kPrimary = Color(0xFFF26B6B);
const Color kPlayButtonBg = Color(0xFFFAD2D2);
const Color kPanelBg = Color(0xFFFDF5F4);
const Color kGrey = Color(0xFF757575);
const Color kDark = Color(0xFF1A1A1A);

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({
    super.key,
    required this.book,
    this.startIndex = 0,
  });

  final BookData book;
  final int startIndex;

  /// Ekran hozir ochiqmi (notification bosilganda ikkinchi marta ochmaslik uchun).
  static bool isOpen = false;

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage>
    with SingleTickerProviderStateMixin {
  final BookRepository _bookRepository = BookRepositoryImpl.getInstance();

  static const Duration _seekStep = Duration(seconds: 10);
  static const double _blockHeight = 190;

  AudioPlayer get _player => AudioPlayerService.instance.player;
  late final AnimationController _panelController;
  final List<StreamSubscription<dynamic>> _subs = [];

  /// Chapter davomiyliklari (servisda saqlanadi, ekran yopilsa ham yo'qolmaydi).
  Map<int, Duration> get _durations => AudioPlayerService.instance.durations;

  int _currentIndex = 0;
  bool _playing = false;
  ProcessingState _processing = ProcessingState.idle;
  LoopMode _loopMode = LoopMode.off;

  bool? _isSaved;
  int? _sleepMinutes;
  Timer? _sleepTimer;

  double? _dragMs; // slider surilayotgandagi qiymat
  double _travel = 1; // panel yurish masofasi (drag uchun)

  @override
  void initState() {
    super.initState();
    NowPlayingPage.isOpen = true;
    _currentIndex = _player.currentIndex ?? widget.startIndex;
    _playing = _player.playing;
    _processing = _player.processingState;
    _loopMode = _player.loopMode;
    _panelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _listenPlayer();
    _initPlayer();
    _addRecent();
    _setSaved();
  }

  void _listenPlayer() {
    _subs.add(_player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _playing = state.playing;
        _processing = state.processingState;
      });
    }));

    _subs.add(_player.currentIndexStream.listen((index) {
      if (!mounted || index == null) return;
      setState(() => _currentIndex = index);
    }));

    // Davomiylik servisda yig'iladi, bu yerda faqat UI yangilanadi.
    _subs.add(_player.durationStream.listen((_) {
      if (mounted) setState(() {});
    }));

    _subs.add(_player.loopModeStream.listen((mode) {
      if (!mounted) return;
      setState(() => _loopMode = mode);
    }));

    _subs.add(_player.errorStream.listen((e) {
      _showError(e.message ?? 'Playback error');
    }));
  }

  Future<void> _initPlayer() async {
    final urls = widget.book.audioUrl;
    if (urls.isEmpty) {
      _showError('No audio found for this book');
      return;
    }

    try {
      // Shu kitob allaqachon yuklangan bo'lsa (notification orqali qaytganda)
      // qayta yuklanmaydi, ijro davom etaveradi.
      final isNew = await AudioPlayerService.instance.loadBook(
        widget.book,
        startIndex: widget.startIndex,
      );
      if (isNew) unawaited(_player.play());
    } on PlayerException catch (e) {
      _showError(e.message ?? 'Failed to load audio');
    } on PlayerInterruptedException catch (_) {
      // Boshqa audio yuklandi yoki player yopildi, e'tibor bermaymiz.
    } catch (e) {
      _showError('$e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _panelController.dispose();
    NowPlayingPage.isOpen = false;
    // Player ataylab dispose qilinmaydi: ekran yopilsa ham audio davom etadi.
    super.dispose();
  }

  // ------------------------------------------------------------------ actions

  Future<void> _togglePlay() async {
    if (_processing == ProcessingState.completed) {
      await _player.seek(Duration.zero, index: 0);
      unawaited(_player.play());
      return;
    }
    if (_playing) {
      await _player.pause();
    } else {
      unawaited(_player.play());
    }
  }

  Future<void> _seekBy(Duration delta) async {
    final total = _player.duration ?? Duration.zero;
    var target = _player.position + delta;
    if (target < Duration.zero) target = Duration.zero;
    if (total > Duration.zero && target > total) target = total;
    await _player.seek(target);
  }

  Future<void> _previous() async {
    if (_player.position > const Duration(seconds: 3) ||
        !_player.hasPrevious) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  Future<void> _next() async {
    if (_player.hasNext) await _player.seekToNext();
  }

  Future<void> _cycleLoopMode() async {
    final next = switch (_loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    await _player.setLoopMode(next);
  }

  Future<void> _playChapter(int index) async {
    if (index == _currentIndex) {
      await _togglePlay();
      return;
    }
    await _player.seek(Duration.zero, index: index);
    unawaited(_player.play());
  }

  void _setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    setState(() => _sleepMinutes = minutes);
    if (minutes == null) return;
    _sleepTimer = Timer(Duration(minutes: minutes), () {
      _player.pause();
      if (mounted) setState(() => _sleepMinutes = null);
    });
  }

  void _showSleepTimerSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Sleep timer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: kPrimary,
                ),
              ),
            ),
            for (final m in const [15, 30, 45, 60])
              ListTile(
                title: Text('$m minutes'),
                trailing: _sleepMinutes == m
                    ? const Icon(Icons.check, color: kPrimary)
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  _setSleepTimer(m);
                },
              ),
            ListTile(
              title: const Text('Off'),
              onTap: () {
                Navigator.pop(ctx);
                _setSleepTimer(null);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------- panel gesture

  bool get _expanded => _panelController.value > 0.5;

  void _togglePanel() {
    if (_expanded) {
      _panelController.reverse();
    } else {
      _panelController.forward();
    }
  }

  void _onPanelDragUpdate(DragUpdateDetails details) {
    _panelController.value -= (details.primaryDelta ?? 0) / _travel;
  }

  void _onPanelDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    if (velocity < -300) {
      _panelController.forward();
    } else if (velocity > 300) {
      _panelController.reverse();
    } else if (_expanded) {
      _panelController.forward();
    } else {
      _panelController.reverse();
    }
  }

  // ----------------------------------------------------------------- helpers

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _chapterNumber(int index) => (index + 1).toString().padLeft(2, '0');

  String _chapterDuration(int index) {
    final d = _durations[index];
    if (d == null) return '--';
    final m = d.inMinutes;
    if (m < 1) return 'Less than a minute';
    return m == 1 ? '1 minute' : '$m minutes';
  }

  double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _panelController,
        builder: (context, _) {
          final t = Curves.easeInOutCubic.transform(_panelController.value);

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: t < 0.5
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: Stack(
              children: [
                // Qizil yarim doira (tepaga chiqib ketadi)
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(0, -t * screenWidth * 0.45),
                    child: Opacity(
                      opacity: 1 - t,
                      child: CustomPaint(painter: _HeaderPainter()),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) =>
                        _buildContent(constraints, t),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(BoxConstraints constraints, double t) {
    final w = constraints.maxWidth;
    final h = constraints.maxHeight;

    // Cover o'lchami
    final coverH = h * 0.325;
    final coverW = math.min(coverH / 1.5, w * 0.6);

    // Panel (CHAPTER) holatlari
    final panelCollapsedH = math.max(h * 0.103, 68.0);
    final panelCollapsedTop = h - panelCollapsedH;

    // Controls bloki holatlari
    final blockTopPlayer = math.min(
      h * 0.605,
      h - panelCollapsedH - _blockHeight - 12,
    );
    final blockTopExpanded = math.max(h * 0.14, 64.0);
    final blockTop = lerpDouble(blockTopPlayer, blockTopExpanded, t)!;

    final panelExpandedTop = blockTopExpanded + _blockHeight + 20;
    final panelTop = lerpDouble(panelCollapsedTop, panelExpandedTop, t)!;
    _travel = math.max(panelCollapsedTop - panelExpandedTop, 1);

    final fade = _clamp01(1 - t * 2.2);

    return Stack(
      children: [
        // Muqova
        Positioned(
          top: h * 0.123 - t * 40,
          left: 0,
          right: 0,
          child: Opacity(
            opacity: fade,
            child: IgnorePointer(
              ignoring: t > 0.5,
              child: Center(child: _buildCover(coverW, coverH)),
            ),
          ),
        ),

        // Chapter / kitob nomi / muallif
        Positioned(
          top: h * 0.485 - t * 40,
          left: 24,
          right: 24,
          child: Opacity(
            opacity: fade,
            child: IgnorePointer(
              ignoring: t > 0.5,
              child: _buildBookInfo(),
            ),
          ),
        ),

        // Progress + boshqaruv tugmalari (tepaga suriladi)
        Positioned(
          top: blockTop,
          left: 28,
          right: 28,
          height: _blockHeight,
          child: Column(
            children: [
              _buildProgress(),
              const SizedBox(height: 18),
              _buildControls(),
              const SizedBox(height: 24),
              _buildExtras(),
            ],
          ),
        ),

        // CHAPTER paneli
        Positioned(
          left: 0,
          right: 0,
          top: panelTop,
          bottom: 0,
          child: _buildPanel(t),
        ),

        // AppBar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _buildHeader(t),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ header

  Widget _buildHeader(double t) {
    final iconColor = Color.lerp(Colors.white, kDark, t)!;
    final titleColor = Color.lerp(Colors.white, kPrimary, t)!;

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(Icons.arrow_back, color: iconColor),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Now Playing',
                style: TextStyle(
                  color: titleColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.more_vert, color: iconColor),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- cover & info

  Widget _buildCover(double width, double height) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => BookReaderScreen(data: widget.book)));
      },
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 14,
              offset: Offset(3, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.network(
            widget.book.imgUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: const Color(0xFFEDEDED),
              child: const Icon(Icons.menu_book, color: AppColors.secondary, size: 48),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookInfo() {
    return Column(
      children: [
        Text(
          'Chapter - ${_chapterNumber(_currentIndex)}',
          style: const TextStyle(color: kPrimary, fontSize: 14),
        ),
        const SizedBox(height: 6),
        Text(
          widget.book.name.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: kGrey, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          widget.book.author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: kGrey,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- progress

  static const TextStyle _timeStyle = TextStyle(color: kGrey, fontSize: 13);

  Widget _buildProgress() {
    return SizedBox(
      height: 36,
      child: StreamBuilder<Duration?>(
        stream: _player.durationStream,
        builder: (context, durationSnapshot) {
          final total =
              durationSnapshot.data ?? _player.duration ?? Duration.zero;

          return StreamBuilder<Duration>(
            stream: _player.positionStream,
            builder: (context, positionSnapshot) {
              final position = positionSnapshot.data ?? Duration.zero;
              final maxMs = total.inMilliseconds.toDouble();
              final hasTotal = maxMs > 0;
              final valueMs = (_dragMs ?? position.inMilliseconds.toDouble())
                  .clamp(0.0, hasTotal ? maxMs : 1.0)
                  .toDouble();

              return Row(
                children: [
                  Text(
                    _fmt(Duration(milliseconds: valueMs.round())),
                    style: _timeStyle,
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 2,
                        activeTrackColor: kPrimary,
                        inactiveTrackColor: const Color(0xFFE3E3E3),
                        thumbColor: kPrimary,
                        disabledThumbColor: kPrimary,
                        disabledActiveTrackColor: kPrimary,
                        disabledInactiveTrackColor: const Color(0xFFE3E3E3),
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 5,
                          disabledThumbRadius: 5,
                          elevation: 0,
                          pressedElevation: 0,
                        ),
                        overlayShape: SliderComponentShape.noOverlay,
                      ),
                      child: Slider(
                        value: valueMs,
                        min: 0,
                        max: hasTotal ? maxMs : 1.0,
                        onChanged:
                        hasTotal ? (v) => setState(() => _dragMs = v) : null,
                        onChangeEnd: (v) async {
                          setState(() => _dragMs = null);
                          await _player.seek(Duration(milliseconds: v.round()));
                        },
                      ),
                    ),
                  ),
                  Text(_fmt(total), style: _timeStyle),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------- controls

  Widget _buildControls() {
    final loading = _processing == ProcessingState.loading ||
        _processing == ProcessingState.buffering;

    return SizedBox(
      height: 64,
      child: Row(
        children: [
          IconButton(
            onPressed: _previous,
            icon: const Icon(Icons.skip_previous_outlined, color: kDark),
          ),
          IconButton(
            onPressed: () => _seekBy(-_seekStep),
            icon: const Icon(Icons.fast_rewind_outlined, color: kDark),
          ),
          const Spacer(),
          Material(
            color: kPlayButtonBg,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _togglePlay,
              child: SizedBox(
                width: 58,
                height: 58,
                child: Center(
                  child: loading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: kPrimary,
                    ),
                  )
                      : Icon(
                    _playing ? Icons.pause : Icons.play_arrow,
                    color: kPrimary,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => _seekBy(_seekStep),
            icon: const Icon(Icons.fast_forward_outlined, color: kDark),
          ),
          IconButton(
            onPressed: _next,
            icon: const Icon(Icons.skip_next_outlined, color: kDark),
          ),
        ],
      ),
    );
  }

  Widget _buildExtras() {
    final loopActive = _loopMode != LoopMode.off;

    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _showSleepTimerSheet,
            icon: Icon(
              Icons.bedtime_outlined,
              color: _sleepMinutes != null ? kPrimary : kGrey,
            ),
          ),
          const SizedBox(width: 32),
          IconButton(
            onPressed: _cycleLoopMode,
            icon: Icon(
              _loopMode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
              color: loopActive ? kPrimary : kGrey,
            ),
          ),
          const SizedBox(width: 32),
          _isSaved == null ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: kPrimary)) :
          IconButton(
            onPressed: () async {
              setState(() => _isSaved = !_isSaved!);
              if (_isSaved!) {
                await _bookRepository.addMarkBook(widget.book);
                Repository.marks[widget.book.id] = true;
              } else {
                await _bookRepository.removeMarkBook(widget.book);
                Repository.marks[widget.book.id] = false;
              }
            },
            icon: Icon(
              _isSaved! ? Icons.bookmark : Icons.bookmark_border,
              color: _isSaved! ? kPrimary : kGrey,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------- panel

  Widget _buildPanel(double t) {
    return Container(
      decoration: const BoxDecoration(
        color: kPanelBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          _buildPanelHeader(t),
          Expanded(
            child: Opacity(
              opacity: _clamp01((t - 0.4) / 0.6),
              child: IgnorePointer(
                ignoring: t < 0.9,
                child: _buildChapterList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelHeader(double t) {
    const chapterText = Text(
      'CHAPTER',
      style: TextStyle(
        color: kPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );

    final up = t < 0.5;
    final chevron = Icon(
      up ? Icons.keyboard_double_arrow_up : Icons.keyboard_double_arrow_down,
      color: kPrimary,
      size: 22,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _togglePanel,
      onVerticalDragUpdate: _onPanelDragUpdate,
      onVerticalDragEnd: _onPanelDragEnd,
      child: SizedBox(
        height: 68,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: up
              ? [chevron, chapterText]
              : [chapterText, chevron],
        ),
      ),
    );
  }

  Widget _buildChapterList() {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final count = widget.book.audioUrl.length;

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(30, 8, 30, 16 + bottomInset),
      itemCount: count,
      separatorBuilder: (_, __) =>
      const Divider(height: 1, thickness: 1, color: Color(0xFFEBE3E2)),
      itemBuilder: (context, index) {
        final isCurrent = index == _currentIndex;

        return InkWell(
          onTap: () => _playChapter(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(
                  isCurrent && _playing
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                  color: kPrimary,
                  size: 24,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chapter ${_chapterNumber(index)} - ${widget.book.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isCurrent ? kDark : const Color(0xFF4A4A4A),
                          fontSize: 15,
                          fontWeight:
                          isCurrent ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _chapterDuration(index),
                        style: const TextStyle(color: kGrey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addRecent() async {
    await _bookRepository.addRecentBook(widget.book);
  }

  void _setSaved() async {
    final isSaved = Repository.marks[widget.book.id];
    if (isSaved == null) {
      _isSaved = await _bookRepository.isSaved(widget.book);
      Repository.marks[widget.book.id] = _isSaved!;
      setState(() {});
    } else {
      setState(() {
        _isSaved = isSaved;
      });
    }
  }
}

/// Tepadagi qizil katta doira: markazi ekrandan biroz yuqorida, chetlari kesilgan.
class _HeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = kPrimary;
    canvas.drawCircle(
      Offset(size.width / 2, -size.width * 0.21),
      size.width * 0.66,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}