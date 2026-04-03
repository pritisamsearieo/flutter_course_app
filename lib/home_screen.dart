import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(

          child: Image.asset("assets/images/aaron-burden-ExG-5lj-MK0-unsplash.jpg"),
        ),
      ),
    );
  }
}
