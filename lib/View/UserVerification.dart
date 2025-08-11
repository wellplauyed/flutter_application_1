import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserVerification extends StatefulWidget {
  const UserVerification({super.key});

  @override
  State<UserVerification> createState() => _UserVerificationState();
}

class _UserVerificationState extends State<UserVerification> {
  bool _isLoading = false;
  bool _emailVerified = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    checkEmailVerified();
  }

  Future<void> checkEmailVerified() async {
    setState(() {
      _isLoading = true;
    });

    User? user = _auth.currentUser;
    await user?.reload(); // Reload to get latest user info

    setState(() {
      _emailVerified = user?.emailVerified ?? false;
      _isLoading = false;
    });

    if (_emailVerified) {
      // Navigate or show success message
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Email successfully verified!')));
      // TODO: Navigate to your app's home screen or next step here
    }
  }

  Future<void> resendVerificationEmail() async {
    try {
      setState(() {
        _isLoading = true;
      });
      await _auth.currentUser?.sendEmailVerification();
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification email resent. Please check your inbox.'),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to resend email: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Verify Your Email')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              _emailVerified
                  ? 'Your email is verified. You can proceed.'
                  : 'A verification email has been sent to your email address. Please verify to continue.',
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (!_emailVerified) ...[
              ElevatedButton(
                onPressed: _isLoading ? null : checkEmailVerified,
                child: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('I have verified my email'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _isLoading ? null : resendVerificationEmail,
                child: Text('Resend Verification Email'),
              ),
            ] else ...[
              ElevatedButton(
                onPressed: () {
                  // Navigate to next screen or home page
                },
                child: Text('Continue'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
