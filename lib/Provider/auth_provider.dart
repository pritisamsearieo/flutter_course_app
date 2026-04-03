import 'package:flutter/material.dart';

//chnageNotifier is a key part of how provider works in Flutter.
// It allows you to create a class that can notify listeners when its state changes.
class AuthProviderNew extends ChangeNotifier {

  //for password visibility
  bool _showPassword = false;
  //creating a getter for the private variable _showloader
  bool get showPassword => _showPassword;

  void setShowPassword(bool value) {
    _showPassword = value;
    notifyListeners(); // Notify listeners that the state has changed
  }

  //for loading
  bool _isloading = false;

  bool get isLoading => _isloading;

  void setIsLoading(bool value) {
    _isloading = value;
    notifyListeners(); // Notify listeners that the state has changed
  }
}
