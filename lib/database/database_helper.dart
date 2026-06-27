// Concept: Dart's asynchronous programming (Future, async/await).
import 'dart:async';
// Concept: 'dart:io' gives access to the device's file system (Directory).
import 'dart:io';
// Concept: 'package:path/path.dart' provides path manipulation utilities (join, basename).
import 'package:path/path.dart';
// Concept: Core SQFlite package to run SQL commands.
import 'package:sqflite/sqflite.dart';
// Concept: 'path_provider' gives the correct application documents directory.
import 'package:path_provider/path_provider.dart';
// Importing our Models.
import '../models/user.dart';
import '../models/task.dart';

// Concept: Singleton Design Pattern.
// We create only ONE instance of DatabaseHelper across the entire app.
class DatabaseHelper {
  // Static private instance (Concept: Singleton Instance).
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  // Factory constructor returning the same instance (Concept: Factory Constructor).
  factory DatabaseHelper() => _instance;
  // Private named constructor (Concept: Private Constructor to prevent external instantiation).
  DatabaseHelper._internal();

  // Concept: Nullable Database object.
  // It stays 'null' until we open the database for the first time.
  static Database? _database;

  // Concept: Getter. This is the main entry point to access the DB.
  // If DB is null, it initializes it; otherwise returns cached instance.
  Future<Database> get database async {
    if (_database != null) return _database!; // '!' means we are sure it's not null.
    _database = await _initDatabase(); // Concept: Lazy Initialization.
    return _database!;
  }

  // Concept: Private method to initialize the database.
  Future<Database> _initDatabase() async {
    // Concept: Getting the path where the app can store persistent data.
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    // Concept: Joining directory path with 'crud_auth.db' file name.
    String path = join(documentsDirectory.path, 'crud_auth.db');

    // Concept: Opening the database.
    // 'version: 1' is for migration management.
    // 'onCreate' runs only if the DB doesn't exist.
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate, // Callback function.
    );
  }

  // Concept: SQL Data Definition Language (DDL).
  // This creates the tables when the DB is first created.
  Future<void> _onCreate(Database db, int version) async {
    // Concept: RAW SQL Query to create 'users' table.
    // 'INTEGER PRIMARY KEY AUTOINCREMENT' -> Auto-incrementing ID.
    // 'UNIQUE' constraint prevents duplicate emails.
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Concept: RAW SQL Query to create 'tasks' table.
    // 'FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE' ->
    // If a user is deleted, all their tasks are automatically deleted (Referential Integrity).
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        dateTime TEXT NOT NULL,
        userId INTEGER NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  // ---------- AUTH (CRUD for USERS) ----------

  // Concept: CREATE operation (Sign Up).
  // 'insert' returns the ID of the newly inserted row (Future<int>).
  Future<int> insertUser(User user) async {
    Database db = await database; // Get the DB instance.
    // Concept: 'db.insert()' automatically generates the INSERT SQL for us.
    return await db.insert('users', user.toMap());
  }

  // Concept: READ operation (Sign In).
  // Queries the DB to find a user with matching email AND password.
  Future<User?> loginUser(String email, String password) async {
    Database db = await database;
    // Concept: 'db.query()' with 'where' clause (Parameterized Query to prevent SQL Injection).
    List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ? AND password = ?', // '?' are placeholders.
      whereArgs: [email, password],       // Values replace placeholders in order.
    );
    // Concept: Checking if the result list is not empty.
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first); // Convert first row to User object.
    }
    return null; // No user found.
  }

  // Concept: READ operation (Email check).
  // Used during Sign Up to prevent duplicate registrations.
  Future<bool> isEmailExists(String email) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return maps.isNotEmpty; // Returns true if any row exists.
  }

  // ---------- CRUD for TASKS ----------

  // Concept: CREATE operation (Add Task).
  Future<int> insertTask(Task task) async {
    Database db = await database;
    return await db.insert('tasks', task.toMap());
  }

  // Concept: READ operation (Get all tasks for a specific user).
  // 'orderBy: 'dateTime DESC'' -> Latest tasks appear first.
  Future<List<Task>> getTasksByUser(int userId) async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'tasks',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'dateTime DESC',
    );
    // Concept: 'List.generate()' is a Dart utility.
    // It loops over the maps and converts each into a Task object.
    return List.generate(maps.length, (i) => Task.fromMap(maps[i]));
  }

  // Concept: UPDATE operation (Edit Task).
  // 'update' returns the number of rows affected (Future<int>).
  Future<int> updateTask(Task task) async {
    Database db = await database;
    return await db.update(
      'tasks',
      task.toMap(), // The new data.
      where: 'id = ?', // Find the task by its ID.
      whereArgs: [task.id],
    );
  }

  // Concept: DELETE operation (Delete Task).
  Future<int> deleteTask(int id) async {
    Database db = await database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ---------- 🆕 CRUD for USERS (Admin Features - Added for User List) ----------

  // CONCEPT: READ (Get all users). Used to display the full list.
  Future<List<User>> getAllUsers() async {
    Database db = await database;
    // Query all users, ordered alphabetically by name.
    List<Map<String, dynamic>> maps = await db.query(
      'users',
      orderBy: 'name ASC',
    );
    // Convert every map in the list to a User object.
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  // CONCEPT: UPDATE (Edit user details like name or password).
  Future<int> updateUser(User user) async {
    Database db = await database;
    return await db.update(
      'users',
      user.toMap(), // The new data.
      where: 'id = ?', // Find the user by ID.
      whereArgs: [user.id],
    );
  }

  // CONCEPT: DELETE (Remove a user).
  // Because of FOREIGN KEY ON DELETE CASCADE, their tasks will be deleted too!
  Future<int> deleteUser(int id) async {
    Database db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}