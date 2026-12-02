import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:book/presentation/screen/library/library_screen.dart';
import 'package:book/presentation/screen/profile/profile_screen.dart';
import 'package:book/presentation/screen/search/search_screen.dart';
import 'package:book/presentation/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../util/audio_player_service.dart';
import '../home/home_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  static const _titles = ['Home', 'Search', 'Library', 'Profile'];

  static const _icons = [
    Icons.home_outlined,
    Icons.search,
    Icons.menu_book_outlined,
    Icons.person_outline,
  ];

  final List<Widget> _pages = [
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: _pages,
        )
      ),

      floatingActionButton: _PlayerPlayButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: AnimatedBottomNavigationBar.builder(
        itemCount: _icons.length,
        activeIndex: _index,
        onTap: (i) => setState(() => _index = i),
        tabBuilder: (int index, bool isActive) {
          final color = isActive ? AppColors.primary : AppColors.secondary;
          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_icons[index], color: color, size: 30),
              const SizedBox(height: 4),
              Text(
                _titles[index],
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
        height: 78,
        gapLocation: GapLocation.center,
        gapWidth: 96,
        notchMargin: 4,
        notchSmoothness: NotchSmoothness.defaultEdge,
        leftCornerRadius: 16,
        rightCornerRadius: 16,
        backgroundColor: AppColors.background,
        splashColor: Colors.transparent,
        splashRadius: 0,
        splashSpeedInMilliseconds: 0,
        scaleFactor: .0,
        elevation: 8,
        shadow: Shadow(
          color: AppColors.onBackground.withAlpha(30),
          blurRadius: 4,
          offset: Offset(0, -0),
        ),
      ),
    );
  }
}

/// Markaziy Play tugmasi: audio player bilan sinxron.
/// - Audio yo'q bo'lsa: xira va bosilmaydi.
/// - Audio bor bo'lsa: ijro vaqtida pause, to'xtaganda play ikonkasi chiqadi
///   va bosilganda to'xtatadi / davom ettiradi.
class _PlayerPlayButton extends StatelessWidget {
  const _PlayerPlayButton({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AudioPlayerService.instance;

    return ValueListenableBuilder<bool>(
      valueListenable: service.hasAudio,
      builder: (context, hasAudio, _) {
        return StreamBuilder<PlayerState>(
          stream: service.player.playerStateStream,
          builder: (context, snapshot) {
            final state = snapshot.data;
            final playing = hasAudio && (state?.playing ?? false);
            final processing = state?.processingState;
            final loading = hasAudio &&
                (processing == ProcessingState.loading ||
                    processing == ProcessingState.buffering);

            return Container(
              width: 84,
              height: 84,
              alignment: Alignment.center,
              child: Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.onBackground.withAlpha(30),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: hasAudio ? 1 : 0.5,
                  child: Material(
                    color: AppColors.primary,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: hasAudio ? service.togglePlay : null,
                      child: SizedBox(
                        width: 58,
                        height: 58,
                        child: Center(
                          child: loading
                              ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                              : Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}