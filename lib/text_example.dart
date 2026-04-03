
import 'package:flutter/cupertino.dart';

class TextExample extends StatelessWidget {
  const TextExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      "Hello, World!",
      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: CupertinoColors.activeBlue),
    );
  }
}
