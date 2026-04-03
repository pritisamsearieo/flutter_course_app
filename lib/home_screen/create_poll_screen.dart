import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_udemy_app/Provider/poll_provider.dart';
import 'package:my_udemy_app/home_screen/map_screen.dart';
import 'package:provider/provider.dart';

class CreatePollScreen extends StatefulWidget {
  final String currentUserId;

  const CreatePollScreen({super.key, required this.currentUserId});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  // TextEditingController pollTitleController = TextEditingController();
  // List<TextEditingController> optionNameControllers = [
  //   TextEditingController(),
  //   TextEditingController(),
  //   TextEditingController(),
  // ];
  //
  // //Images list
  // List<File?> optionImages = [null, null, null];
  //
  // //ImagePicker to pick images from gallery
  // final ImagePicker _imagePicker = ImagePicker();
  //
  // //loader variable to show a loading indicator when the poll is being created
  // bool loader = false;

  //above commented code is moved to the provider class(poll provider) to make the
  // code cleaner and more maintainable and also to follow
  // the best practices of state management in flutter
  @override
  Widget build(BuildContext context) {
    //wrapped this scaffold with builder and replaced with consumer

    return Consumer<PollProvider>(
      builder: (_, pollProvider, child) {
        return Scaffold(
          appBar: AppBar(title: Text("Create a Poll"), centerTitle: true),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: .all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.grey.withOpacity(0.25)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 5,
                        spreadRadius: 1,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    controller: pollProvider.pollTitleController,
                    decoration: InputDecoration(
                      labelText: 'Poll Title',
                      fillColor: Colors.grey.withOpacity(0.25),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                for (int i = 0; i < 3; i++)
                  Container(
                    margin: EdgeInsets.only(top: 10),
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.pinkAccent.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: pollProvider.optionNameControllers[i],
                            decoration: InputDecoration(
                              labelText: "option ${i + 1} Name",
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        SizedBox(width: 15),
                        GestureDetector(
                          onTap: () {
                            pollProvider.pickImage(i);
                          },
                          child: pollProvider.optionImages[i] != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    pollProvider.optionImages[i]!,
                                    height: 50,
                                    width: 50,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(0.25),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  height: 40,
                                  width: 40,
                                  child: Icon(
                                    Icons.image,
                                    color: Colors.black45,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                Consumer<PollProvider>(
                  builder: (_, pollProvider, child) {
                    return SizedBox(height: 15);
                  },
                ),
                pollProvider.loader
                    ? Center(
                        child: CircularProgressIndicator(color: Colors.orange),
                      )
                    : Center(
                        child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orangeAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                              ),

                              onPressed: () {
                                //call the submit poll functions
                                // submitPoll(widget.currentUserId, context);
                                //here now we are using the checkSubmissionPossible instead of submitPoll function because we need to check the validation of the form before submitting the poll and if the validation
                                // is successful then we will call the submitPoll function
                                //pollProvider.submitPoll(widget.currentUserId, context);
                                pollProvider.checkSubmissionPossible(
                                  widget.currentUserId,
                                  context,
                                );
                              },
                              child: Text(
                                "Create Poll",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            SizedBox(height: 10, width: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orangeAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                              ),

                              onPressed: () async {
                                final LatLng? result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MapScreen(),
                                  ),
                                );
                                if (result != null) {
                                  pollProvider.latlng = GeoPoint(
                                    result.latitude,
                                    result.longitude,
                                  );
                                }
                              },
                              child: Text(
                                "Choose location",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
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

  //pasted these below methods in poll_provider

  //   //Method for picking a image from gallery
  //   Future<void> pickImage(int i) async {
  //     final pickedFile = await _imagePicker.pickImage(
  //       source: ImageSource.gallery,
  //       imageQuality: 40, // IMPORTANT: compress image
  //     );
  //
  //     if (pickedFile != null) {
  //       File imageFile = File(pickedFile.path);
  //
  //       // Read image as bytes
  //       List<int> imageBytes = await imageFile.readAsBytes();
  //
  //       // Convert to Base64
  //       String base64Image = base64Encode(imageBytes);
  //
  //       // Save locally (optional for preview)
  //       setState(() {
  //         optionImages[i] = imageFile;
  //       });
  //
  //       // Upload to Firestore
  //       await FirebaseFirestore.instance
  //           .collection('questions')
  //           .doc('question_$i')
  //           .set({'imageBase64': base64Image});
  //
  //       print("Image uploaded to Firestore!");
  //     }
  //   }
  //
  //   //method for checking does the form is valid for submission
  //   bool validateForm(BuildContext context) {
  //     if (pollTitleController.text.isEmpty) {
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(SnackBar(content: Text("Title is required")));
  //       return false;
  //     }
  //     //condition for checking for the option field
  //
  //     for (int i = 0; i < optionNameControllers.length; i++) {
  //       if (optionNameControllers[i].text.isEmpty) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text("Option ${i + 1} name is required")),
  //         );
  //         return false;
  //       }
  //       //condition for checking the image field
  //       //now added else to check both conditions for the image field
  //       // and option name field and show the error message accordingly
  //       else if (optionImages.contains(null)) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(content: Text("All options must have an image")),
  //         );
  //         return false;
  //       }
  //     }
  //     return true;
  //   }
  //
  //   //method for submit poll function
  //   void submitPoll(String userId, BuildContext context) async {
  //     if (!validateForm(context)) {
  //       return;
  //     }
  //     //showing the loader when the poll is being created
  //     setState(() {
  //       loader = true;
  //     });
  //     //working with firebase to storing the polls
  //     try {
  //       //get a poll doc,here collection is a table in firebase
  //       final pollDoc = FirebaseFirestore.instance
  //           .collection('polls')
  //           .doc(); //it creates a new document in collection
  //       //getting the id of the document which is created by firebase itself
  //       final pollId = pollDoc.id;
  //       final List<Map<String, dynamic>> options = [];
  //       for (int i = 0; i < 3; i++) {
  //         final imageUrl = await uploadImage(optionImages[i]!, pollId, i);
  //         //here we need to handle errors of image upload, if the image upload fails we should not create the poll and show an error message to the user
  //         if (imageUrl == null) {
  //           throw Exception("Image upload failed for option ${i + 1}");
  //         }
  //         //if the image upload is successful we will add the option to the options list
  //         options.add({
  //           'name': optionNameControllers[i].text,
  //           'imageUrl': imageUrl,
  //           'votes': 0,
  //         });
  //
  //         //document reference to store the poll data in firebase
  //         await pollDoc.set({
  //           'pollId': pollId,
  //           'title': pollTitleController.text,
  //           'options': options,
  //           'createdAt': FieldValue.serverTimestamp(),
  //           'creatorId': userId,
  //           "total_Votes": 0,
  //         });
  //       }
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(SnackBar(content: Text("Poll created successfully")));
  //       //after creating the poll we will pop the create poll screen and go back to the home screen
  //     } catch (e) {
  //       ScaffoldMessenger.of(
  //         context,
  //       ).showSnackBar(SnackBar(content: Text("Failed to create Poll")));
  //     } finally {
  //       setState(() {
  //         loader = false;
  //       });
  //     }
  //   }
  // }
  //
  // //passing the pollDd because anything we want to store in firebase we need to have the pollId and also passing the
  // // index of the option to store the image in a specific path in firebase storage
  // // Future<String?> uploadImage(File optionImage, String pollId, int i) async {
  // //   try {
  // //     final storageRef = FirebaseStorage.instance.ref().child(
  // //       "poll/$pollId${i.toString()}_$pollId.jpg",
  // //     );
  // //     final uploadImage = await storageRef.putFile(optionImage);
  // //     return await uploadImage.ref.getDownloadURL();
  // //   } catch (e) {
  // //     log("Error uploading image: ${e.toString()}");
  // //     return null;
  // //   }
  // // }
  //
  // Future<String?> uploadImage(File optionImage, String pollId, int i) async {
  //   try {
  //     List<int> imageBytes = await optionImage.readAsBytes();
  //
  //     // prevent Firestore 1MB crash
  //     if (imageBytes.length > 900000) {
  //       print("Image too large");
  //       return null;
  //     }
  //
  //     String base64Image = base64Encode(imageBytes);
  //
  //     await FirebaseFirestore.instance.collection('polls').doc(pollId).set({
  //       'options': {
  //         '$i': {'imageBase64': base64Image},
  //       },
  //     }, SetOptions(merge: true));
  //
  //     return base64Image;
  //   } catch (e) {
  //     log("Error uploading image: ${e.toString()}");
  //     return null;
  //   }
  // }
}
