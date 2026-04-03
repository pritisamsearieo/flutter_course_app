
import 'package:flutter/material.dart';

class StatefulWidgetExample extends StatefulWidget {
  const StatefulWidgetExample({super.key});

  @override
  State<StatefulWidgetExample> createState() => _StatefulWidgetExampleState();
}

class _StatefulWidgetExampleState extends State<StatefulWidgetExample> {


  @override
  Widget build(BuildContext context) {
    int counter = 1;
    void counterAdd(){
      counter++;
      setState(() {

      });
    }
    return SafeArea(
      child: Scaffold(
        
        body: Column(
          children: [
            Text("Counter ${counter}"),
            ElevatedButton(onPressed: (){
              counterAdd();
            }, child: Text("Click me"))
          ],
        ),
      ),
    );
  }
}
