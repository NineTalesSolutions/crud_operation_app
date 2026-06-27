import 'package:flutter/material.dart';
import 'screens/signin_screen.dart';
import 'screens/signup_screen.dart';

void main() {
  runApp(const MyApp()); // Concept: runApp() is the entry point of any Flutter app.
}

class MyApp extends StatelessWidget { // Concept: Stateless because it doesn't change.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter SQFlite CRUD',
      theme: ThemeData(primarySwatch: Colors.blue), // Concept: Global Theme.
      initialRoute: '/', // Concept: First screen to load.
      routes: {
        '/': (context) => const SignInScreen(), // Concept: Named Routing.
        '/signup': (context) => const SignUpScreen(),
      },
      debugShowCheckedModeBanner: false, // Removes the debug banner.
    );
  }
}