

import 'package:shared_preferences/shared_preferences.dart';

//creating a Shared Preferences class
class SyncPrefs{

  static Future<void> setUnsyncedStatus(bool value) async{


final prefs = await SharedPreferences.getInstance();
//setting the value of has_unsynced_polls in shared preferences to the provided value
await prefs.setBool('has_unsynced_polls', value);
  }

  //function creation which tells that the data to be synced to Firebase
static Future<bool> hasUnsyncedPolls() async {

    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('has_unsynced_polls') ?? false;
}
}

//after this go to poll provider class in checkSubmissionPossible method