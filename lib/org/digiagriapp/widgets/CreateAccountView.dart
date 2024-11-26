import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:smashlibs/smashlibs.dart';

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

  @override
  void initState() {
    String? serverUrl =
        GpPreferences().getStringSync(FemApi.FEMAPI_KEY_BASEURL);
    if (serverUrl != null) {
      _serverUrlController.text = serverUrl;
    }
    String? serverUser =
        GpPreferences().getStringSync(FemApi.FEMAPI_KEY_USERNAME);
    if (serverUser != null) {
      _usernameController.text = serverUser;
    }
    String? serverPwd =
        GpPreferences().getStringSync(FemApi.FEMAPI_KEY_PASSWORD);
    if (serverPwd != null) {
      _passwordController.text = serverPwd;
      _verifyPasswordController.text = serverPwd;
    }

    super.initState();
  }

  Future<void> _createAccount() async {
    if (_formKey.currentState!.validate()) {
      String url = _serverUrlController.text;
      String email = _emailController.text;
      String username = _usernameController.text;
      String password = _passwordController.text;

      await GpPreferences().setString(FemApi.FEMAPI_KEY_BASEURL, url);
      await GpPreferences().setString(FemApi.FEMAPI_KEY_USERNAME, username);
      await GpPreferences().setString(FemApi.FEMAPI_KEY_PASSWORD, password);

      try {
        var payload = {
          'email': email,
          'username': username,
          'password1': password,
          'password2': password,
        };
        Map<String, dynamic> error = {};
        String? response = await FemApi().registerNewUser(url, payload, error);
        if (error.isNotEmpty) {
          String errorString = error['error'] ?? 'Unknown error';
          SmashDialogs.showErrorDialog(context, errorString);
        } else {
          var prompt =
              'Account creation request sent, please check your email for further instructions.';
          if (response != null) {
            prompt = response;
          }
          SmashDialogs.showInfoDialog(context, prompt);
        }
      } catch (e) {
        SmashDialogs.showErrorDialog(context, e.toString());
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
