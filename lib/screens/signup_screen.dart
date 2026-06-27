import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user.dart';
import 'signin_screen.dart';

// Concept: StatefulWidget because we need to manage loading states and form data.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // Concept: GlobalKey<FormState> - Used to validate the entire form at once.
  final _formKey = GlobalKey<FormState>();
  // Concept: TextEditingController - Controllers to read the text typed by the user.
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _db = DatabaseHelper(); // Instance of our DB Helper.
  bool _isLoading = false; // Concept: Boolean flag to show/hide CircularProgressIndicator.

  // Concept: Async method triggered by the "Create Account" button.
  Future<void> _signUp() async {
    // Concept: Form validation. If any validator fails, this returns false.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true); // Concept: Rebuild UI to show loading spinner.

    String email = _emailController.text.trim(); // Removing whitespace.

    // Concept: Check if email already exists (using our READ operation).
    bool exists = await _db.isEmailExists(email);
    if (exists) {
      // Concept: ScaffoldMessenger shows a SnackBar (temporary popup message).
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email already registered!')),
      );
      setState(() => _isLoading = false);
      return;
    }

    // Concept: Creating a User object.
    User newUser = User(
      name: _nameController.text.trim(),
      email: email,
      password: _passwordController.text.trim(),
    );

    // Concept: INSERT operation (Create).
    await _db.insertUser(newUser);

    setState(() => _isLoading = false);

    // Concept: Navigator.pushReplacement - Replaces the current screen with SignIn.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account Created! Please Sign In.')),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey, // Attach the GlobalKey.
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Concept: TextFormField with 'validator' - Form validation logic.
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) => v!.isEmpty ? 'Enter name' : null, // If null -> valid.
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Enter email' : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true, // Concept: Hides the input text.
                validator: (v) => v!.length < 4 ? 'Min 4 chars' : null,
              ),
              const SizedBox(height: 20),
              // Concept: Conditional rendering based on _isLoading.
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _signUp,
                child: const Text('Create Account'),
              ),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SignInScreen()),
                ),
                child: const Text('Already have an account? Sign In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}