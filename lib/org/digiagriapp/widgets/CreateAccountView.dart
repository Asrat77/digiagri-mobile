import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CreateAccountPage extends StatefulWidget {
  @override
  _CreateAccountPageState createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _serverUrlController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _verifyPasswordController =
      TextEditingController();

  Future<void> _createAccount() async {
    if (_formKey.currentState!.validate()) {
      // Placeholder for server request; use `_serverUrlController.text`, etc. here
      String url = _serverUrlController.text;
      String email = _emailController.text;
      String username = _usernameController.text;
      String password = _passwordController.text;

      try {
        // Replace with actual request logic
        final response = await http.post(
          Uri.parse(url),
          body: {
            'email': email,
            'username': username,
            'password': password,
          },
        );

        if (response.statusCode == 200) {
          // Account creation successful
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Account created successfully!'),
          ));
        } else {
          // Error response
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Failed to create account: ${response.body}'),
          ));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Account')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _serverUrlController,
                decoration: InputDecoration(labelText: 'Server URL'),
                validator: (value) {
                  final urlPattern =
                      r'^(https?:\/\/)?[\w\-]+(\.[\w\-]+)+[\w\-\._~:/?#[\]@!\$&()*+,;=.]+$';
                  if (value == null || value.isEmpty) {
                    return 'Server URL is required';
                  } else if (!RegExp(urlPattern).hasMatch(value)) {
                    return 'Enter a valid URL';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Email is required' : null,
              ),
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(labelText: 'Username'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Username is required'
                    : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) => value == null || value.isEmpty
                    ? 'Password is required'
                    : null,
              ),
              TextFormField(
                controller: _verifyPasswordController,
                decoration: InputDecoration(labelText: 'Verify Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please verify your password';
                  } else if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _createAccount,
                child: Text('Create Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
