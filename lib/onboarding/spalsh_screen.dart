import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:my_udemy_app/Seervices/auth_services.dart';
import 'package:my_udemy_app/home_screen/home_show_poll_screen.dart';
import 'package:page_transition/page_transition.dart';

import '../email_password_firebase.dart';

class SpalshScreen extends StatefulWidget {
  const SpalshScreen({super.key});

  @override
  State<SpalshScreen> createState() => _SpalshScreenState();
}

class _SpalshScreenState extends State<SpalshScreen> {
  @override
  @override
  void initState() {
    super.initState();
    navigateToNextScreen();
  }

  Future<void> navigateToNextScreen() async {
    await Future.delayed(Duration(seconds: 2));

    try {
      bool isLoggedIn = await AuthServices.userLogin();

      Navigator.pushAndRemoveUntil(
        context,
        PageTransition(
          child: isLoggedIn ? HomeShowPollScreen() : EmailPasswordFirebase(),
          type: PageTransitionType.fade,
        ),
        (route) => false,
      );
    } catch (e) {
      Navigator.pushAndRemoveUntil(
        context,
        PageTransition(
          type: PageTransitionType.fade,
          child: EmailPasswordFirebase(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          "assets/images/splash_pic.png",
          height: 850,
          width: 650,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
