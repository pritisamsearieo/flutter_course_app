import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:my_udemy_app/helper/prefs_helper.dart';
import 'package:my_udemy_app/services/connectivity_service.dart';
import 'package:page_transition/page_transition.dart';

import '../helper/database_helper.dart';
import 'create_poll_screen.dart';
import 'edit_poll_screen.dart';

class HomeShowPollScreen extends StatefulWidget {
  const HomeShowPollScreen({super.key});

  @override
  State<HomeShowPollScreen> createState() => _HomeShowPollScreenState();
}

class _HomeShowPollScreenState extends State<HomeShowPollScreen> {
  //taking the current user id from the auth service and will pass
  // this id to the create poll screen to identify the user who created the
  // poll and also to show the posted polls of the current user in the posted tab
  final _currentUserID = FirebaseAuth.instance.currentUser!.uid;

  //getting user current location
  Position? _userPosition;

  @override
  void initState() {
    super.initState();
    _fetchUserLocation();
  }
void _fetchUserLocation() async{
  try{
    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      _userPosition = position;
    });
  }catch(e){
    debugPrint("Error fetching user location: $e");

  }
}
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Creates a Poll"),
          centerTitle: true,
          actions: [IconButton(icon: Icon(Icons.settings), onPressed: () {})],
          bottom: TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: Colors.orange,
            unselectedLabelColor: Colors.black,
            labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            tabs: [
              Tab(text: "All"),
              Tab(text: "Posted"),
              Tab(text: "Voted"),
            ],
          ),
        ),

        body: TabBarView(
          children: [
            //seeing the polls created by current user
            _buildAllPolls(),
            //seeing the polls created by other users
            _buildPostedPolls(),
            Container(child: Center(child: Text("All Polls"))),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              PageTransition(
                child: CreatePollScreen(currentUserId: _currentUserID),
                type: PageTransitionType.fade,
              ),
            );
          },
          child: Icon(Icons.add),
        ),
      ),
    );
  }

  //This method is responsible for building the UI for displaying all the polls created by the current user. It uses a StreamBuilder to listen to changes in the 'polls' collection in Firestore, specifically filtering for documents where the 'creatorId' field matches the current user's ID. Whenever there are changes in the Firestore collection, the StreamBuilder
  // will automatically update the UI to reflect those changes.
  Widget _buildAllPolls() {
    if(_userPosition == null){
      return Center(child: CircularProgressIndicator(color: Colors.orange));

    }
    //it listens to a stream and if there are any changes in Firebase collection it's going to reflect that immediately.
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('polls')
          .where('creatorId', isNotEqualTo: _currentUserID)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: Colors.orange));
        }
        const double  maxDistanceInMeters = 5000;
        final polls = snapshot.data!.docs;
        final allpolls = polls.where((element)
        {
          final data = element.data() as Map<String,dynamic>;
          if(data['position'] == null || data['position'] is! GeoPoint ){
            return false;
          }
          final GeoPoint pollPosition = data['position'];
          final double distance = Geolocator.distanceBetween(
            _userPosition!.latitude,
            _userPosition!.longitude,
            pollPosition.latitude,
            pollPosition.longitude,
          );
          return distance <= maxDistanceInMeters;
        }).toList();
        return polls.isEmpty
            ? Center(
                child: Text(
                  "No Poll Available",
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 20,
                    fontWeight: .w500,
                  ),
                ),
              )
            : ListView.builder(
                itemCount: polls.length,
                itemBuilder: (context, index) {
                  final poll = polls[index];
                  //it will build the poll card for each poll document retrieved from Firestore
                  return _buildPollCard(poll, showUserVote: true);
                },
              );
      },
    );
  }

  //DocumentsSnapshot is a Firebase reference to a document in the Firestore database,
  // and it contains the data of that document. The _buildPollCard method takes a DocumentSnapshot as an argument, extracts the relevant data from it, and builds a UI card to display the poll
  // information, including the title, options, and vote counts.
  //with firebase the code as below:
  // Widget _buildPollCard(DocumentSnapshot poll) {
  //   final data = poll.data() as Map<String, dynamic>;
  //   final options = data['options'] as List<dynamic>;
  //   return Padding(
  //     padding: .symmetric(horizontal: 20, vertical: 10),
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.circular(15),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.grey.withOpacity(0.3),
  //             blurRadius: 12,
  //             spreadRadius: 2,
  //             offset: Offset(0, 2),
  //           ),
  //         ],
  //       ),
  //       child: Padding(
  //         padding: .all(15),
  //         child: Column(
  //           crossAxisAlignment: .start,
  //           children: [
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Expanded(
  //                   child: Text(
  //                     data['title'],
  //                     textAlign: TextAlign.center,
  //                     style: TextStyle(
  //                       fontSize: 18,
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.black,
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             Divider(
  //               color: Colors.orangeAccent,
  //               thickness: 1,
  //               height: 20,
  //             ), //it's used to add a surf line between the title and the options
  //
  //             SizedBox(height: 10),
  //             for (var i = 0; i < options.length; i++) ...[
  //               Container(
  //                 margin: EdgeInsets.symmetric(),
  //                 padding: .all(12),
  //                 decoration: BoxDecoration(
  //                   color: Colors.white,
  //                   borderRadius: BorderRadius.circular(10),
  //                   border: Border.all(color: Colors.grey.withOpacity(0.2)),
  //                   boxShadow: [
  //                     BoxShadow(
  //                       color: Colors.grey.withOpacity(0.2),
  //                       blurRadius: 6,
  //                       spreadRadius: 1,
  //                       offset: Offset(0, 3),
  //                     ),
  //                   ],
  //                 ),
  //                 child: Row(
  //                   crossAxisAlignment: CrossAxisAlignment.center,
  //                   children: [
  //   ClipRRect(
  //   borderRadius: BorderRadius.circular(10),
  //   child: options[i]['imageBase64'] != null
  //   ? Image.memory(
  //   base64Decode(options[i]['imageBase64']),
  //   height: 50,
  //   width: 50,
  //   fit: BoxFit.cover,
  //   )
  //       : Icon(
  //   Icons.image_not_supported,
  //   color: Colors.grey,
  //   size: 50,
  //   ),
  //   ),
  //                     SizedBox(width: 15),
  //                     Expanded(
  //                       child: Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           Text(
  //                             options[i]['name'],
  //                             textAlign: TextAlign.center,
  //                             style: TextStyle(
  //                               fontSize: 16,
  //                               fontWeight: .w500,
  //                               color: Colors.black87,
  //                             ),
  //                           ),
  //                           SizedBox(height: 8),
  //                           LinearProgressIndicator(
  //                             value: (options[i]['votes'] ?? 0.0) / 10,
  //                             color: Colors.orange,
  //                             backgroundColor: Colors.grey[300],
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //
  //                     //Vote button Creation
  //                     SizedBox(width: 15),
  //                     ElevatedButton(
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: Colors.orange,
  //                         shape: RoundedRectangleBorder(
  //                           borderRadius: BorderRadiusGeometry.circular(8),
  //                         ),
  //                         padding: EdgeInsets.symmetric(
  //                           horizontal: 16,
  //                           vertical: 10,
  //                         ),
  //                       ),
  //                       onPressed: () {},
  //                       child: Text(
  //                         "Vote",
  //                         style: TextStyle(fontSize: 14, color: Colors.white),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //             SizedBox(height: 5),
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.end,
  //               children: [
  //                 TextButton.icon(
  //                   onPressed: () {
  //                     Navigator.push(context, MaterialPageRoute(builder: (context) => EditPollScreen(poll:poll)));
  //
  //   },
  //                   icon: Icon(Icons.edit),
  //                   label: Text(
  //                     "Edit",
  //                     style: TextStyle(color: Colors.orangeAccent),
  //                   ),
  //                 ),
  //                 SizedBox(width: 5),
  //                 TextButton.icon(
  //                   onPressed: () {},
  //                   icon: Icon(Icons.delete),
  //                   label: Text("Delete", style: TextStyle(color: Colors.red)),
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  //with the base64 the code as:
  Widget _buildPollCard(DocumentSnapshot poll, {bool showUserVote = false}) {
    final data = poll.data() as Map<String, dynamic>;
    final options = data['options'] as List<dynamic>;
    return Padding(
      padding: .symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 2,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: .all(15),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      data['title'],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(
                color: Colors.orangeAccent,
                thickness: 1,
                height: 20,
              ), //it's used to add a surf line between the title and the options

              SizedBox(height: 10),
              for (var i = 0; i < options.length; i++) ...[
                Container(
                  margin: EdgeInsets.symmetric(),
                  padding: .all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 6,
                        spreadRadius: 1,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child:
                            //from here only the part is get changed for the image showing in the poll card
                            options[i]['imageUrl'] != null &&
                                options[i]['imageUrl'].toString().isNotEmpty
                            ? Image.network(
                                options[i]['imageUrl'],
                                height: 50,
                                width: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                    size: 50,
                                  );
                                },
                              )
                            : Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 50,
                              ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              options[i]['name'],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: .w500,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: (options[i]['votes'] ?? 0.0) / 10,
                              color: Colors.orange,
                              backgroundColor: Colors.grey[300],
                            ),
                            if (showUserVote &&
                                options[i]['voters'] != null &&
                                (options[i]['voters'] as List).contains(
                                  _currentUserID,
                                ))
                              Padding(
                                padding: .only(top: 4),
                                child: Text(
                                  'You Voted',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: .bold,
                                    color: Colors.orange,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      //Vote button Creation
                      SizedBox(width: 15),
                      if (showUserVote)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          ),
                          onPressed: () {
                            handleVote(poll.id, i, _currentUserID, context);
                          },
                          child: Text(
                            "Vote",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black45,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 5),
              if (!showUserVote)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditPollScreen(poll: poll),
                          ),
                        );
                      },
                      icon: Icon(Icons.edit),
                      label: Text(
                        "Edit",
                        style: TextStyle(color: Colors.orangeAccent),
                      ),
                    ),
                    SizedBox(width: 5),
                    TextButton.icon(
                      onPressed: () {
                        deletePoll(poll.id, context);
                      },
                      icon: Icon(Icons.delete),
                      label: Text(
                        "Delete",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  //Function creation for the delete button

  Future<void> deletePoll(String pollId, BuildContext context) async {
    try {
      final isOnline = await ConnectivityService().checkNow();
      if (isOnline) {
        DocumentSnapshot pollDoc = await FirebaseFirestore.instance
            .collection('pools')
            .doc(pollId)
            .get();
        if (pollDoc.exists) {
          List<dynamic> options = pollDoc['options'] ?? [];
          for (var option in options) {
            if (option['imageUrl'] != null) {
              String imageUrl = option['imageUrl'];
              String? filepath = Uri.decodeFull(
                Uri.parse(imageUrl).pathSegments.lastWhere(
                  (element) => element.contains('poll'),
                  orElse: () => '',
                ),
              );
              if (filepath.isNotEmpty) {
                await FirebaseStorage.instance.ref(filepath).delete();
              }
            }
          }
          await FirebaseFirestore.instance
              .collection('polls')
              .doc(pollId)
              .delete();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Poll deleted")));
        }
      } else {
        final db = DatabaseHelper();
        await db.insertPollForDeletion(pollId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Poll will be deleted when you are online")),
        );
        await SyncPrefs.setUnsyncedStatus(true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error occured while deleting the poll $e")),
      );
    }
  }

  //Widget for the poll section
  Widget _buildPostedPolls() {
    //it listens to a stream and if there are any changes in Firebase collection it's going to reflect that immediately.
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('polls')
          .where('creatorId', isEqualTo: _currentUserID)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: Colors.orange));
        }
        final polls = snapshot.data!.docs;
        return polls.isEmpty
            ? Center(
                child: Text(
                  "No posted Poll Available",
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 20,
                    fontWeight: .w500,
                  ),
                ),
              )
            : ListView.builder(
                itemCount: polls.length,
                itemBuilder: (context, index) {
                  final poll = polls[index];
                  //it will build the poll card for each poll document retrieved from Firestore
                  return _buildPollCard(poll, showUserVote: true);
                },
              );
      },
    );
  }

  //vote function creation
  Future<void> handleVote(
    String pollId,
    int optionIndex,
    String currentUserId,
    BuildContext context,
  ) async {
    try {
      final pollDoc = FirebaseFirestore.instance
          .collection('polls')
          .doc(pollId);
      final pollSnapshot = await pollDoc.get();
      if (pollSnapshot.exists) {
        final data = pollSnapshot.data() as Map<String, dynamic>;
        final totalVotes = data['total_votes'];
        final options = data['options'] as List<dynamic>;

        for (var option in options) {
          if (option['voters'] != null &&
              (option['voters'] as List).contains(currentUserId)) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('You have already voted')));
          }
          return;
        }
        final voters = options[optionIndex]['voters'] ?? [];
        voters.add(currentUserId);
        options[optionIndex]['voters'] = voters;

        options[optionIndex]['votes'] =
            (options[optionIndex]['votes'] ?? 0) + 1;

        await pollDoc.update({
          'options': options,
          'total_votes': totalVotes + 1,
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Vote cast successfully')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to submit poll $e")));
    }
  }
}
