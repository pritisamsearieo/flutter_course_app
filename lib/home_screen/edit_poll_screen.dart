import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_udemy_app/Provider/poll_provider.dart';
import 'package:provider/provider.dart';


class EditPollScreen extends StatefulWidget {
  final DocumentSnapshot poll;

  const EditPollScreen({super.key, required this.poll});

  @override
  State<EditPollScreen> createState() => _EditPollScreenState();
}

class _EditPollScreenState extends State<EditPollScreen> {
  //this edit class is almost similar to create poll class but here we will prefill the data in the text fields and also show the existing
  // images if any and allow the user to change them if they want to

  //commented it due to provider
  // final titleController = TextEditingController();
  // List<TextEditingController> optionsNameControllers = [];
  // final List<File?> optionImages = [null, null, null];
  //
  //
  // final ImagePicker _imagePicker = ImagePicker();
  // bool loader = false;

  //this init state method will prefill the data in the text fields and also populate the existing images
  // list with the urls of the existing images if any
  // it will get called first whenever the edit post scree is get created
  @override
  void initState() {
    super.initState();

    //commented below code because we are using provider for state management and in the poll provider we have already implemented the method to prefill the data
    // in the text fields and also show the existing images if any

    // final data = widget.poll.data() as Map<String, dynamic>;
    //
    // titleController.text = data['title'];
    //
    // final options = List<Map<String, dynamic>>.from(data['options']);
    //
    // optionsNameControllers = [];
    // existingImages!.clear();
    //
    // for (var option in options) {
    //   optionsNameControllers
    //       .add(TextEditingController(text: option['name'] ?? ''));
    //
    //   existingImages!.add(option['imageUrl'] ?? '');
    // }
    //
    // // Ensure we always have 3 items (since UI expects 3)
    // while (optionsNameControllers.length < 3) {
    //   optionsNameControllers.add(TextEditingController());
    //   existingImages!.add('');
    // }

  //  here
    //we calling the initialize poll method from the provider to prefill the data
    // in the text fields and also show the existing images if any

    final provider = Provider.of<PollProvider>(context, listen: false);
    provider.initializePoll(widget.poll);

  }

  @override
  Widget build(BuildContext context) {
    //wrapping the scaffold with the builder  and then replace with consumer
    return Consumer<PollProvider>(
      builder: (_,pollProvider,child){ {
        return Scaffold(
          appBar: AppBar(title: Text("Edit poll"), centerTitle: true),
          body: SingleChildScrollView(
            child: Column(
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
                    controller: pollProvider.pollTitleController,
                    decoration: InputDecoration(labelText: "Edit Poll"),
                  ),
                ),

            for (int i = 0; i < 3; i++)
        Container(
          margin: EdgeInsets.only(top: 10),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.pinkAccent.withOpacity(0.25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [

              // 🔹 Row 1 → TextField + Image
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: pollProvider.optionNameControllers[i],
                      decoration: InputDecoration(
                        labelText: "Option ${i + 1} Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () =>pollProvider.pickImage(i),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: pollProvider.optionImages[i] != null
                          ? Image.file(
                        pollProvider.optionImages[i]!,
                        height: 50,
                        width: 50,
                        fit: BoxFit.cover,
                      )
                          : pollProvider.existingImages![i].isNotEmpty
                          ? Image.network(
                        pollProvider.existingImages![i],
                        height: 50,
                        width: 50,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        height: 50,
                        width: 50,
                        color: Colors.grey.shade300,
                        child: Icon(Icons.image),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),

              // 🔹 Row 2 → Button
              Align(
                alignment: Alignment.centerRight,
                child: pollProvider.loader
                    ? SizedBox(
                  height: 25,
                  width: 25,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : ElevatedButton(
                  onPressed: () {
                    pollProvider.updatePoll(widget.poll.id, context);
                  },
                  child: Text("Edit Poll"),
                ),
              ),
            ],
          ),
        )
              ],
            ),
          ),
        );
      }}
    );
  }

  //commented below method cause we have used the provider and in the poll provider we have already implemented the update poll method and also the pick image
// method so no need to implement it here again

  // //Method for picking a image from gallery
  // Future<void> pickImage(int i) async {
  //   final pickedFile = await _imagePicker.pickImage(
  //     source: ImageSource.gallery,
  //   );
  //   if (pickedFile != null) {
  //     optionImages[i] = File(pickedFile.path);
  //     setState(() {
  //       optionImages[i] = File(pickedFile.path);
  //     });
  //   }
  // }
  //
  // //method for checking does the form is valid for submission
  // bool validateForm(BuildContext context) {
  //   if (titleController.text.isEmpty) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("Title is required")));
  //     return false;
  //   }
  //   //condition for checking for the option field
  //
  //   for (int i = 0; i < optionsNameControllers.length; i++) {
  //     if (optionsNameControllers[i].text.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("Option ${i + 1} name is required")),
  //       );
  //       return false;
  //     }
  //   }
  //   return true;
  // }


}
