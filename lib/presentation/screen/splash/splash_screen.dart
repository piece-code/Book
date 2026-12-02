import 'package:book/presentation/screen/register/register_screen.dart';
import 'package:flutter/material.dart';

import '../../../data/repository/impl/user_repository_impl.dart';
import '../main/main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    enter();
  }

  void enter() {
    Future.delayed(const Duration(seconds: 2), () async {
      final isLoggedIn = UserRepositoryImpl.getInstance().isLoggedIn();
      if(isLoggedIn) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => RegisterScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff_E4E4E4),
      body: Image.asset('assets/img/img_splash.png',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}
