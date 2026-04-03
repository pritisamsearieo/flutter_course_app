import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_udemy_app/helper/database_helper.dart';
import 'package:my_udemy_app/helper/prefs_helper.dart';

import '../services/connectivity_service.dart';

class PollProvider extends ChangeNotifier {
  TextEditingController pollTitleController = TextEditingController();
  List<TextEditingController> optionNameControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  final List<String>? existingImages = []; //it's a part of snapshot already

  //
  GeoPoint? latlng;
  //Images list
  List<File?> optionImages = [null, null, null];

  //ImagePicker to pick images from gallery
  final ImagePicker _imagePicker = ImagePicker();

  //loader variable to show a loading indicator when the poll is being created
  bool loader = false;

  PollProvider() {
    startConnectivitySync();
  }

  //creating a constructor for the provider to initialize the data when we are in edit poll screen
  void startConnectivitySync() {
    final service = ConnectivityService();
    service.internetStatusStream.listen((online) async {
      if (online) {
        await trySyncLocalPolls();
      }
    });
  }

  //Method for picking a image from gallery
  Future<void> pickImage(int i) async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 40, // IMPORTANT: compress image
    );

    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);

      // Read image as bytes
      List<int> imageBytes = await imageFile.readAsBytes();

      // Convert to Base64
      String base64Image = base64Encode(imageBytes);

      //commented setState because we are using provider for state management
      // and we will notify the listeners to update the UI
      // Save locally (optional for preview)
      // setState(() {
      //   optionImages[i] = imageFile;
      // });
      optionImages[i] = imageFile;

      notifyListeners(); // Notify listeners to update UI if needed

      // Upload to Firestore
      await FirebaseFirestore.instance
          .collection('questions')
          .doc('question_$i')
          .set({'imageBase64': base64Image});

      print("Image uploaded to Firestore!");
    }
  }

  //method for checking does the form is valid for submission
  bool validateForm(BuildContext context) {
    if (pollTitleController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Title is required")));
      return false;
    }
    //condition for checking the location field
    if(latlng == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Location is required")));
      return false;
    } //for assigning the position to the lat long go to create poll screen

    //condition for checking for the option field
    for (int i = 0; i < optionNameControllers.length; i++) {
      if (optionNameControllers[i].text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Option ${i + 1} name is required")),
        );
        return false;
      }
      //condition for checking the image field
      //now added else to check both conditions for the image field
      // and option name field and show the error message accordingly
      else if (optionImages.contains(null)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("All options must have an image")),
        );
        return false;
      }
    }
    return true;
  }

  //method creation for saving data into database
  Future<void> checkSubmissionPossible(
    String creatorId,
    BuildContext context,
  ) async {
    //here we are checking that internet is on or not if it's on then data get saved into Firebase else it will save in Local database

    final isOnline = await ConnectivityService().checkNow();
    if (isOnline) {
      submitPoll(creatorId, context);

      //here we are setting the value of has_unsynced_polls to true in shared
      // preferences because we have created a new poll
      // and it needs to be synced to firebase when the internet is back
      await SyncPrefs.setUnsyncedStatus(false);
    } else {
      if (!validateForm(context)) return;

      try {
        final optionNames = optionNameControllers
            .map((controller) => controller.text)
            .toList();
        final optionFiles = optionImages;
        await DatabaseHelper().insertPollWithFiles(
          pollId: generateRandomId(),
          title: pollTitleController.text,
          creatorId: creatorId,
          createdAt: DateTime.now(),
          optionNames: optionNames,
          optionFiles: optionFiles,
        );
        //showing a message saying the data was submitted into our local database
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("No internet. Poll data saved locally")),
        );
        //setting the value of has_unsynced_polls to true in shared preferences because
        // we have created a new poll and it needs to
        // be synced to firebase when the internet is back
        await SyncPrefs.setUnsyncedStatus(true);
      } catch (_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Failed to save poll locally")));
      }
      ;
    }
  }

  //creating a new method which is checking frequently if the data is there in local database synced to firebase

  Future<void> trySyncLocalPolls() async {
    final hasUnsynced = await SyncPrefs.hasUnsyncedPolls();
    //if online and has unsynced polls then we will sync the data to firebase
    final isOnline = await ConnectivityService().checkNow();

    if (hasUnsynced && isOnline) {
      final db = DatabaseHelper();
      final localPolls = await db
          .getAllPolls(); //creating this getAllPolls method in database helper
      // class to get all the polls from local database

      for (var poll in localPolls) {
        //creating a folder in database in Firebase

        final pollDoc = FirebaseFirestore.instance.collection('polls').doc();
        final pollId = pollDoc.id;
        final title = poll['title'];
        final creatorId = poll['creatorId'];
        final status = poll['status'];
        final totalVotes = poll['total_votes'];
        final options = await db.getOptionsForPoll(
          poll['id'],
        ); //creating this getOptionsForPoll method in database helper class to get the options for a specific poll from local database

        if (status == 'add') {
          final List<Map<String, dynamic>> firebaseOptions = [];
          for (int i = 0; i < options.length; i++) {
            final option = options[i];
            final name = option['name'];
            final imagePath = option['imageUrl'];
            final imageFile = File(imagePath);
            final imageUrl = await uploadImage(imageFile, pollId, i);
            firebaseOptions.add({
              'name': name,
              'imageUrl': imageUrl,
              'votes': option['votes'] ?? 0,
            });
          }
          final createdAt = DateTime.fromMicrosecondsSinceEpoch(
            poll['createdAt'],
          );

          await FirebaseFirestore.instance.collection('polls').doc(pollId).set({
            'pollid': pollId,
            'title': title,
            'creatorId': creatorId,
            'createdAt': createdAt,
            'total_votes': totalVotes,
            'options': firebaseOptions,
          });
        } else if (status == 'update') {
          final List<Map<String, dynamic>> firebaseOptions = [];
          for (int i = 0; i < options.length; i++) {
            final option = options[i];
            final imagePath = option['name'];
            String? imageUrl;
            if (imagePath.startsWith('http')) {
              imageUrl = imagePath;
            } else {
              final imageFile = File(imagePath);
              imageUrl = await uploadImage(imageFile, pollId, i);
            }
            firebaseOptions.add({
              'name': option['name'],
              'imageUrl': imageUrl,
              'votes': option['votes'] ?? 0,
            });
          }

          await FirebaseFirestore.instance
              .collection('polls')
              .doc(poll['id'])
              .update({'title': title, 'options': firebaseOptions});
        } else if (status == 'delete') {
          DocumentSnapshot pollDoc = await FirebaseFirestore.instance
              .collection('polls')
              .doc(poll['id'])
              .get();
          if (pollDoc.exists) {
            List<dynamic> options = pollDoc['options'] ?? [];

            for (var option in options) {
              if (option['imageUrl'] != null) {
                String imageUrl = option['imageUrl'];
                String? filePath = Uri.decodeFull(
                  Uri.parse(imageUrl).pathSegments.lastWhere(
                    (element) => element.contains('polls'),
                    orElse: () => '',
                  ),
                );

                if(filePath.isNotEmpty){
                  await FirebaseStorage.instance.ref(filePath).delete();
                }
              }
            }
            await FirebaseFirestore.instance.collection('polls').doc(poll['id']).delete();
          }
        }
        for(var poll in localPolls){
          await db.deletePoll(poll['id']);
          
        }
        await SyncPrefs.setUnsyncedStatus(false);
      }
    }
  }

  //this method creates a new ID every time
  String generateRandomId([int length = 20]) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rand = math.Random.secure();
    return List.generate(
      length,
      (index) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  //method for submit poll function
  void submitPoll(String userId, BuildContext context) async {
    if (!validateForm(context)) {
      return;
    }
    //commented setState because we are using provider for state management
    // and we will notify the listeners to update the UI

    //showing the loader when the poll is being created
    // setState(() {
    //   loader = true;
    // });
    //working with firebase to storing the polls
    try {
      //get a poll doc,here collection is a table in firebase
      final pollDoc = FirebaseFirestore.instance
          .collection('polls')
          .doc(); //it creates a new document in collection
      //getting the id of the document which is created by firebase itself
      final pollId = pollDoc.id;
      final List<Map<String, dynamic>> options = [];
      for (int i = 0; i < 3; i++) {
        final imageUrl = await uploadImage(optionImages[i]!, pollId, i);
        //here we need to handle errors of image upload, if the image upload fails we should not create the poll and show an error message to the user
        if (imageUrl == null) {
          throw Exception("Image upload failed for option ${i + 1}");
        }
        //if the image upload is successful we will add the option to the options list
        options.add({
          'name': optionNameControllers[i].text,
          'imageUrl': imageUrl,
          'votes': 0,
        });

        //document reference to store the poll data in firebase
        await pollDoc.set({
          'pollId': pollId,
          'title': pollTitleController.text,
          'position': latlng,  //for storing the location data in firebase
          'options': options,
          'createdAt': FieldValue.serverTimestamp(),
          'creatorId': userId,
          "total_Votes": 0,
        });
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Poll created successfully")));
      //after creating the poll we will pop the create poll screen and go back to the home screen
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to create Poll")));
    } finally {
      //removed setstate because we are using provider for state
      // management and we will notify the listeners to update the UI

      // setState(() {
      //   loader = false;
      // }
      // );

      notifyListeners();
    }
  }

  //passing the pollDd because anything we want to store in firebase we need to have the pollId and also passing the
  // index of the option to store the image in a specific path in firebase storage
  // Future<String?> uploadImage(File optionImage, String pollId, int i) async {
  //   try {
  //     final storageRef = FirebaseStorage.instance.ref().child(
  //       "poll/$pollId${i.toString()}_$pollId.jpg",
  //     );
  //     final uploadImage = await storageRef.putFile(optionImage);
  //     return await uploadImage.ref.getDownloadURL();
  //   } catch (e) {
  //     log("Error uploading image: ${e.toString()}");
  //     return null;
  //   }
  // }
  Future<String?> uploadImage(File optionImage, String pollId, int i) async {
    try {
      List<int> imageBytes = await optionImage.readAsBytes();

      // prevent Firestore 1MB crash
      if (imageBytes.length > 900000) {
        print("Image too large");
        return null;
      }

      String base64Image = base64Encode(imageBytes);

      await FirebaseFirestore.instance.collection('polls').doc(pollId).set({
        'options': {
          '$i': {'imageBase64': base64Image},
        },
      }, SetOptions(merge: true));

      return base64Image;
    } catch (e) {
      log("Error uploading image: ${e.toString()}");
      return null;
    }
  }

  //method from the edit poll screen:
  void updatePoll(String pollId, BuildContext context) async {
    if (!validateForm(context)) {
      return;
    }
    //commented setState because we are using provider for state management
    //showing the loader when the poll is being created
    // setState(() {
    //   loader = true;
    // });

    loader = true;
    notifyListeners();
    //working with firebase to storing the polls

    final isonline = await ConnectivityService().checkNow();
    try {
      final List<Map<String, dynamic>> options = [];
      for (int i = 0; i < 3; i++) {
        String? imageUrl = existingImages![i];
        if (optionImages[i] != null) {
          if (isonline) {
            imageUrl = await uploadImage(optionImages[i]!, pollId, i);
          } else {
            imageUrl = optionImages[i]!.path;
          }
        }
        //if the image upload is successful we will add the option to the options list
        options.add({
          'name': optionNameControllers[i].text,
          'imageUrl': imageUrl,
        });
      }
      if (isonline) {
        await FirebaseFirestore.instance.collection('polls').doc(pollId).update(
          {'title': pollTitleController.text, 'options': options},
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Poll edited successfully")));
        //after creating the poll we will pop the create poll screen and go back to the home screen
      } else {
        final db = DatabaseHelper();
        await db.updatePollWithOptions(
          pollId,
          pollTitleController.text,
          options,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to edit Poll")));
    } finally {
      //removed setstate because we are using provider for state
      // setState(() {
      //   loader = false;
      // });
      loader = false;
      notifyListeners();
    }
  }

  //function for clearing the controllers and images after creating the poll or editing the poll

  void initializePoll(DocumentSnapshot poll) {
    final data = poll.data() as Map<String, dynamic>;

    pollTitleController.text = data['title'];

    final options = List<Map<String, dynamic>>.from(data['options']);

    optionNameControllers = [];
    existingImages!.clear();

    for (var option in options) {
      optionNameControllers.add(
        TextEditingController(text: option['name'] ?? ''),
      );

      existingImages!.add(option['imageUrl'] ?? '');
    }

    // Ensure we always have 3 items (since UI expects 3)
    while (optionNameControllers.length < 3) {
      optionNameControllers.add(TextEditingController());
      existingImages!.add('');
    }
  }
}
