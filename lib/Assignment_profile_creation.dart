import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AssignmentProfileCreation extends StatefulWidget {
  const AssignmentProfileCreation({super.key});

  @override
  State<AssignmentProfileCreation> createState() =>
      _AssignmentProfileCreationState();
}

class _AssignmentProfileCreationState extends State<AssignmentProfileCreation> {
  List<String> list = [
    "Edit Profile",
    "Add Pin",
    "Settings",
    "invite a friend",
    "Logout",
  ];
  List<IconData> iconList = [
    Icons.edit,
    Icons.lock,
    Icons.settings,
    Icons.person_add,
    Icons.logout,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: Center(child: Text("Profile"))),
        body: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 100,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        height: 80,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.blueAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(
                          "https://www.pngall.com/wp-content/uploads/5/Profile-PNG-High-Quality-Image.png",
                        ),
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.blueAccent,
                      ),
                      Icon(Icons.edit, color: Colors.red, size: 20),

                    ],
                  ),
                  SizedBox(height: 10),
                  Text("Priti Samse", style: TextStyle(fontSize: 30)),
                  Container(
                    height: 40,

                    margin: EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      color: Colors.pinkAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        "priti.samse@gmail.com",
                        style: TextStyle(color: Colors.white, fontSize: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: Icon(
                      iconList[index],
                      color: Colors.blueAccent,
                      size: 25,
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.grey,
                      size: 15,
                    ),
                    title: Text(list[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
