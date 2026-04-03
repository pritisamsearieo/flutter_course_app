import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseNotificationService {
  //creating a singleton instance of the service
  FirebaseMessaging messages = FirebaseMessaging.instance;

  //instance of flutter local notifications plugin to show local notifications when the app is in foreground
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  //function creation
  //this method setsup how the app reacts when the user opens the app by tapping on a notification.
  Future<void> setupInteractMessage(BuildContext context) async {
    //creating instance of a remote message
    //get initial message checks if the app was opened from a terminated state via notification
    RemoteMessage? initialMessage = await messages.getInitialMessage();
    if (initialMessage != null) {
      FirebaseMessaging.onMessageOpenedApp.listen((event) {});
      //onMessaging opened app is listen to the stream of messages that are opened when the app is in background or foreground,
      // and it triggers the callback when a notification is tapped and the app is opened.
    }
  }

  //need device notification for receiving the notification,where as each device have a unique token so it can receive
  //notifications
//getDeviceToken fetches uniqe FCM device token used by Firebase to send push notifications to this device
  Future<String> getDeviceToken() async {
    String? token = await messages.getToken();
    messages.onTokenRefresh.listen((event) {
      //onTokenRefresh continuously listens to changes
      token = event;
    });
    return token!;
  }

  //function creation to request user to allow notification permission
//this method will ask the user for permissions to show notifications on iOS
  void requestNotificationPermissions() async {
    NotificationSettings settings = await messages.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      log('User granted provisional permission');
    } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
      log('User denied permission');
    }
  }

  //Function creation to handle foreground notifications
//by default FCM notifications don't show automatically when the app is open and in foreground, so we need to handle
// them manually and show local notifications using flutter_local_notifications plugin
  Future<void> foregroundMessages() async {
    await messages.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        _showLocalNotification(message.notification!);
      }
    });
  }


  //this defined how the notification should appear,a priority,importance,icons etc.
  Future<void> _showLocalNotification(RemoteNotification message) async {
    var androidDetails = AndroidNotificationDetails(
      //need some unique id for the notification, so we can use the messageId from the remote message
      'channel_id',
      'channel_name',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_launcher',
    );

    //create a function to initialize plugin first
    //this tells us to use the app icon and then itialize the plugin with the settings
    //if this method is not intialized and will not set our app icon,notifications will not be displayed
    Future<void> initLocalNotifications() async {
      var androidIntialize = AndroidInitializationSettings('app_icon');
      var initializationSettings = InitializationSettings(
        android: androidIntialize,
      );
      await flutterLocalNotificationsPlugin.initialize(
        settings: initializationSettings,
      );
    }

    var platformDetails = NotificationDetails(android: androidDetails);
    await flutterLocalNotificationsPlugin.show(
      id: 0,
      title: message.title,
      body: message.body,
      notificationDetails: platformDetails,
    );
  }
}
