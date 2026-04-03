import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:my_udemy_app/home_screen/create_poll_screen.dart';
import 'package:my_udemy_app/home_screen/home_show_poll_screen.dart';
import 'package:page_transition/page_transition.dart';

class AuthServices {
  //For the SignUp
  static Future<String> signUpWithEmail(String email, String password) async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "Sign-up successful";
    } catch (e) {
      return "Error during sign-up: ${e.toString()}";
    }
  }

  static void showSnackbar(String message, BuildContext context) {
    final snackBar = SnackBar(
      content: Text(message, style: TextStyle(color: Colors.white)),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 3),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  //To actually show the message form our Sign up with email
  static handleSignUp(
    String email,
    String password,
    BuildContext context,
  ) async {
    String message = await signUpWithEmail(email, password);
    showSnackbar(message, context);
  }

  //For the SignIn

  static Future<String> signInWithEmail(String email, String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return "Sign-in successful";
    } catch (e) {
      return "Error during sign-in: ${e.toString()}";
    }
  }

  static handleSignIn(
    String email,
    String password,
    BuildContext context,
  ) async {
    String message = await signInWithEmail(email, password);
    if (message == "Sign-in successful") {
      Navigator.push(
        context,
        PageTransition(
          type: PageTransitionType.fade,
          child: HomeShowPollScreen(),
        ),
      );
    }
    showSnackbar(message, context);
  }

  static final GoogleSignIn _googleSignIn =
      GoogleSignIn(); //it handles all GoogleSignIn operations
  //implementing the Google-SignIn
  //Static method - can be called without creating an AuthServices object
  //Returns a Future that will complete with either:
  // Map<String, dynamic> - user data if successful
  // null - if sign-in fails or is cancelled
  // async - this method performs asynchronous operations

  static Future<Map<String, dynamic>?> signInWithGoogle() async {
    //Opens the Google account selection dialog
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    //Returns:
    // GoogleSignInAccount object if user selects an account
    // null if user cancels the sign-in//If user cancels (no account selected), exit the method
    // Returns null to indicate sign-in was cancelled
    if (googleUser == null) {
      return null;
    }

    //Exchanges the user's account info for authentication tokens
    // Gets accessToken and idToken from Google
    // These tokens prove the user's identity to Firebase
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    //Creates a Firebase credential using Google's tokens
    // GoogleAuthProvider.credential() creates a bridge between Google and Firebase
    // The tokens verify the user's identity with Firebase
    try {
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      //Uses the credential to sign the user into Firebase
      // If it's the first time, Firebase creates a new user account
      // Returns a UserCredential containing user info
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);
      log(userCredential.toString());
      return null;
    } catch (e) {
      log("Error during Google Sign-In: ${e.toString()}");
      return null;
    }
  }

  //ForgotPassword

  static Future<void> resetForgetPasswordSendEmail(
    String email,
    BuildContext context,
  ) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      showSnackbar(
        "Password reset email sent. Please check your inbox.",
        context,
      );
    } catch (e) {
      showSnackbar(
        "Error sending password reset email: ${e.toString()}",
        context,
      );
    }
  }

  //new method to check weather the user is logged in or not
  static Future<bool> userLogin() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return true;
    }
    return false;
  }
}
