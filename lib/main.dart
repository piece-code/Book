import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:book/data/local/hive_helper.dart';
import 'package:book/presentation/screen/now_playing/now_playing.dart';
import 'package:book/presentation/screen/splash/splash_screen.dart';
import 'package:book/util/audio_player_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/local/app_pref.dart';
import 'firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await GoogleSignIn.instance.initialize();
  await Supabase.initialize(
    url: 'https://wfodzenflwhkycnivndb.supabase.co/',
    publishableKey: 'sb_publishable_UTicV6dpZ1uSZBL28zalwg_091rpszn',
  );
  await AppPref.init();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.audiobooks.channel.audio',
    androidNotificationChannelName: 'Audiobook playback',
    androidNotificationOngoing: true,
  );
  await HiveHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  StreamSubscription<bool>? _clickSub;

  @override
  void initState() {
    super.initState();
    // Notification bosilganda (Android) Now Playing ekranini ochamiz.
    _clickSub = AudioService.notificationClicked.listen((clicked) {
      if (clicked) _openNowPlaying();
    });
  }

  void _openNowPlaying() {
    final book = AudioPlayerService.instance.currentBook;
    if (book == null || NowPlayingPage.isOpen) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => NowPlayingPage(book: book)),
      );
    });
  }

  @override
  void dispose() {
    _clickSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
          fontFamily: 'UniNeueRegular'
      ),
      home: const SplashScreen(),
    );
  }
}
