import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../View/RegistrationForm.dart';
import '../View/UserVerification.dart';

class SignEmail extends StatefulWidget {
  const SignEmail({super.key});

  @override
  State<SignEmail> createState() => _SignEmailState();
}

class _SignEmailState extends State<SignEmail> {
  final _formKey = GlobalKey<FormState>();
  String companyEmail = '';
  bool _isLoading = false;

  Future<void> handleSubmit(BuildContext context) async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      setState(() {
        _isLoading = true;
      });

      try {
        const defaultPassword = "TempPassword123!";
        FirebaseAuth auth = FirebaseAuth.instance;

        // Create user with timeout
        await auth
            .createUserWithEmailAndPassword(
              email: companyEmail.trim(),
              password: defaultPassword,
            )
            .timeout(const Duration(seconds: 15));

        // Send email verification
        await auth.currentUser?.sendEmailVerification();

        setState(() {
          _isLoading = false;
        });

        // Navigate to verification screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const UserVerification()),
        );
      } on TimeoutException catch (_) {
        setState(() {
          _isLoading = false;
        });

        _showErrorDialog(
          context,
          "Timeout Error",
          "Request timed out. Please check your internet connection and try again.",
        );
      } on FirebaseAuthException catch (e) {
        setState(() {
          _isLoading = false;
        });

        _showErrorDialog(
          context,
          "Error",
          e.message ?? "An unknown error occurred.",
        );
      }
    }
  }

  void _showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                SizedBox(height: screenHeight * 0.02),

                // ⬅️ Back Button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),

                // 🔠 Title
                const Text(
                  "What's your company email?",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.left,
                ),

                const SizedBox(height: 8),

                // 📄 Subtitle
                const Text(
                  'Enter the email where you can be contacted. No one will see this on your profile.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                  textAlign: TextAlign.left,
                ),

                const SizedBox(height: 24),

                // 📧 Email Input
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your company email';
                    }
                    final emailPattern = RegExp(
                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                    );
                    if (!emailPattern.hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                  onSaved: (value) => companyEmail = value ?? '',
                ),

                const SizedBox(height: 24),

                // 🟩 Next Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => handleSubmit(context),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Next'),
                  ),
                ),

                const SizedBox(height: 12),

                // 📱 Switch to Phone
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegistrationForm(),
                        ),
                      );
                    },
                    child: const Text('Sign up with Phone Number'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
