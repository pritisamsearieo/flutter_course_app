import 'dart:developer';

import 'package:flutter/material.dart';

class ContainerWidget extends StatefulWidget {
  const ContainerWidget({super.key});

  @override
  State<ContainerWidget> createState() => _ContainerWidgetState();
}

class _ContainerWidgetState extends State<ContainerWidget> {
  TextEditingController userController = TextEditingController();
List<String> list = ["Priti","Prachi","Yogesh"];
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 8),
          child: GestureDetector(
            onTap: () {
              log("Button Presses");
            },

            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 60,
                        width: 200,
                        padding: EdgeInsets.all(16),
                        //margin: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          border: Border.all(color: Colors.black, width: 2),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 5,
                              blurRadius: 7,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text("Login Button"),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 60,
                        width: 200,
                        padding: EdgeInsets.all(16),
                        margin: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          border: Border.all(color: Colors.black, width: 2),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 5,
                              blurRadius: 7,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text("Login Button"),
                      ),
                    ),
                  ],
                ),
                Divider(height: 20, thickness: 2, color: Colors.black),

                Center(
                  child: CircleAvatar(
                    minRadius: 50,
                    maxRadius: 50,
                    backgroundColor: Colors.amber,
                    backgroundImage: NetworkImage(
                      "https://www.pngall.com/wp-content/uploads/5/Profile-PNG-High-Quality-Image.png",
                    ),
                  ),
                ),
                TextFormField(
                  controller: userController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: "Username",

                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                    suffixIcon: Icon(Icons.visibility_off),
                    hintText: "Enter your username",
                  ),
                ),
                SizedBox(height: 20),

                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(height: 100, width: 100, color: Colors.red),

                    Container(height: 60, width: 60, color: Colors.blue),
                    Text("data"),
                  ],
                ),

                ListTile(
                  title: Text("User Profile"),
                  subtitle: Text("This is the user profile section"),
                  leading: CircleAvatar(
                    backgroundColor: Colors.amber,
                    child: Icon(Icons.person),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    log("User Profile Tapped");
                  },
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                     return  ListTile(
                        title: Text(list[index]),
                        subtitle: Text("This is the user profile section"),
                        leading: CircleAvatar(
                          backgroundColor: Colors.amber,
                          child: Icon(Icons.person),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          log("User Profile Tapped");
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
