import 'package:flutter/material.dart';

String? validateName(String? v) =>
    (v ?? '').trim().length < 2 ? 'At least 2 characters' : null;

String? validateEmail(String? v) =>
    (v ?? '').contains('@') ? null : 'Enter an email';

class FormWarmup extends StatefulWidget {
  const FormWarmup({super.key});

  @override
  State<FormWarmup> createState() => _FormWarmupState();
}

class _FormWarmupState extends State<FormWarmup> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form')),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: validateName,
            ),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: validateEmail,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (_key.currentState!.validate()) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Saved')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
