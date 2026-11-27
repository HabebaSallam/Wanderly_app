import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/presence_service.dart';
import 'validators.dart';
import 'welcome_screen.dart';


class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController(
    text: FirebaseAuth.instance.currentUser!.email,
  );
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _travelStyleController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _travelStyleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Name field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                ),
                validator: Validators.validateName,
              ),

              const SizedBox(height: 16),

              // Email field
              TextFormField(
                controller: _emailController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email',
                ),
                validator: Validators.validateEmail,
              ),

              const SizedBox(height: 16),

              // Phone field
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                ),
                validator: Validators.validatePhone,
              ),

              const SizedBox(height: 16),

              // Travel style field
              TextFormField(
                controller: _travelStyleController,
                decoration: const InputDecoration(
                  labelText: 'Travel style',
                ),
                validator: Validators.validateTravelStyle,
              ),

              const SizedBox(height: 24),

              // Continue button

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final id = FirebaseAuth.instance.currentUser!.uid;
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(id)
                        .set({
                          'userId': id,
                          'name': _nameController.text,
                          'email': _emailController.text,
                          'phone': _phoneController.text,
                          'travelStyle': _travelStyleController.text,
                          'createdAt': FieldValue.serverTimestamp(),
                        })
                        .catchError((e) => print('Failed to save profile: $e'));

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WelcomeScreen(
                          name: _nameController.text,
                      ),
                     ),
                    );

                    PresenceService.start();
                  }
                },
                child: const Text('Continue'),
               ),

            ],
          ),
        ),
      ),
    );
  }
}
