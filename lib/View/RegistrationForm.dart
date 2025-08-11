import 'dart:ui';

import 'package:flutter/material.dart';
import '../View/UserVerification.dart';
import '../models/user_model.dart';
import '../View/SignEmail.dart';
import '../controllers/account_controller.dart';

class RegistrationForm extends StatefulWidget {
  const RegistrationForm({super.key});

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final _formKey = GlobalKey<FormState>();
  String mobileNumber = '';
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    AccountController.startAccountCreation();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await _handleBack(context);
        if (shouldExit) Navigator.of(context).pop();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () async {
                          final shouldExit = await _handleBack(context);
                          if (shouldExit) Navigator.of(context).pop();
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 4.0),
                    child: Text(
                      "What's your mobile number?",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      'Enter the mobile number where you can be contacted. No one will see this on your phone.',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  buildTextFormField(
                    label: 'Mobile Number',
                    onSaved: (value) => mobileNumber = value?.trim() ?? '',
                    keyboardType: TextInputType.phone,
                    onChanged: (value) {
                      setState(() {
                        _isDirty = value.isNotEmpty;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your mobile number';
                      }
                      final usPattern = RegExp(
                        r'^(\+1|1)?\s*\(?\d{3}\)?[-.\s]?\d{3}[-.\s]?\d{4}$',
                      );
                      final phPattern = RegExp(r'^(\+63|0)9\d{9}$');
                      if (!usPattern.hasMatch(value) &&
                          !phPattern.hasMatch(value)) {
                        return 'Please enter a valid mobile number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.only(top: 7.0),
                    child: Text(
                      'You may receive SMS notifications about your account. We will never share your number with anyone.',
                      style: TextStyle(fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        final shouldProceed = await _handlePop(
                          context,
                          mobileNumber,
                        );
                        if (shouldProceed) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const UserVerification(),
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Next'),
                  ),
                  const SizedBox(height: 17),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignEmail()),
                      );
                    },
                    child: const Text('Sign up with email'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextFormField({
    required String label,
    required FormFieldSetter<String> onSaved,
    required TextInputType keyboardType,
    required ValueChanged<String> onChanged,
    required FormFieldValidator<String> validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        keyboardType: keyboardType,
        onSaved: onSaved,
        validator: validator,
        onChanged: onChanged,
      ),
    );
  }

  Future<bool> _handlePop(BuildContext context, String mobileNumber) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        titlePadding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Make sure your device is nearby',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'We will send a code to $mobileNumber to confirm your account.',
              style: const TextStyle(fontSize: 14),
              softWrap: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Edit number'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  Future<bool> _handleBack(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Creating Account'),
        content: const Text(
          "Do you want to stop creating your account? If you stop now, you'll lose any progress you've made.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continue Creating Account'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop Creating Account'),
          ),
        ],
      ),
    );

    if (result == true) {
      AccountController.resetProgress();
      return true;
    }
    return false;
  }
}
