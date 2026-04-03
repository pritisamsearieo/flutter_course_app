import 'dart:async';
import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  //creating a singleton class,which means only one instance of the class will
  // be used across the entire apps lifecycle,so there is no memory leaks
  static final DatabaseHelper instance = DatabaseHelper._internal();

  //internal means that internally that instance will be used within the class
  factory DatabaseHelper() => instance;

  DatabaseHelper._internal();

  //this variable used to access the database
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database =
        await _initDB(); //assinging the initialized database to the variable
    return _database!;
  }

  //creating a db method to initialize the database and create tables if they don't exist

  Future<Database> _initDB() async {
    //get the path to the database file
    final dbPath = await getDatabasesPath();
    //creating a path for particular database file
    final path = join(dbPath, 'my_database.db');

    //open the database,if it doesn't exist it will be created
    return await openDatabase(
      path,
      version: 1,
      //onCreate method is the part where we create actual tables in database.
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE polls(
            id TEXT PRIMARY KEY,
            title TEXT,
            creatorId TEXT,
            createdAt INTEGER,
            total_votes INTEGER,
            status TEXT
          )
        ''');

        //creating the options table which will store the options for each poll
        await db.execute('''
          CREATE TABLE poll_options(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            pollId TEXT,
            name TEXT,
            imageUrl TEXT,
            votes INTEGER,
            FOREIGN KEY(pollId) REFERENCES polls(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  //creating a function to insert data into the database

  Future<void> insertPollWithFiles({
    required String pollId,
    required String title,
    required String creatorId,
    required DateTime createdAt,
    required List<String> optionNames,
    required List<File?> optionFiles,
  }) async {
    final db = await database;
    await db.insert('polls', {
      'id': pollId,
      'title': title,
      'creatorId': creatorId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'total_votes': 0,
      'status': 'add',
      // this status will be used to identify that the poll is
      // in the process of being created and not yet uploaded to the server
    });
    for (int i = 0; i < optionNames.length; i++) {
      final filepath = optionFiles[i]?.path;
      await db.insert('poll_options', {
        'pollId': pollId,
        'name': optionNames[i],
        'imageUrl': filepath,
        'votes': 0,
      });
      //then in poll provider class where we have created the submit poll method for submitting,in that class will create a method
      // that submits data to our database instead.
    }
  }

  Future<List<Map<String, dynamic>>> getAllPolls() async {
    final db = await database;
    return await db.query('polls');
  }

  //creating a function which will return the list of poll options
Future<List<Map<String,dynamic>>> getOptionsForPoll(String pollId) async{

    final db = await database;
    return await db.query(
      'poll_options',
      where: 'pollId = ?',
      whereArgs: [pollId],
    );
}


  Future<void> updatePollWithOptions(String pollId,
      String newTitle,
      List<Map<String, dynamic>> updateOptions,) async {
    final db = await DatabaseHelper().database;
    final existingPolls = await db.query(
      'polls',
      where: 'id = ?',
      whereArgs: [pollId],
    );
    if (existingPolls.isEmpty) {
      await db.insert('polls', {
        'id': pollId,
        'title': newTitle,
        'status': 'update',
      });
    }
    else {
      await db.update(
        'polls', {
        'title': newTitle,
        'status': 'update',
      },
        where: 'id = ?',
        whereArgs: [pollId],
      );
    }
    await db.delete('poll_options', where: 'pollId = ?', whereArgs: [pollId]);
    for (var option in updateOptions) {
      await db.insert('poll_options', {
        'pollId': pollId,
        'name': option['name'],
        'imageUrl': option['imageUrl'],
        'votes': 0,
      });
    }


  }

  Future<void> insertPollForDeletion(String pollId) async {
    final db = await database;
    await db.insert('polls',
        {
          'id': pollId,
          'title': '',
          'creatorId': '',
          'createdAt': DateTime.now().millisecondsSinceEpoch,
          'total_votes': 0,
          'status': 'delete',
        }
    );
  }

  Future<void> deletePoll(String pollId) async {
    final db = await database;
    await db.delete('poll_options', where: 'id = ?', whereArgs: [pollId]);
  }
}
