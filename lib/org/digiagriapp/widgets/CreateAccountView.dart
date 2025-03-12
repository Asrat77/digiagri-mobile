import 'dart:convert';

import 'package:DigiAgriApp/org/digiagriapp/api/api_connection.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:url_launcher/url_launcher_string.dart';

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

  bool _isWaiting = false;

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

  static Future<bool?> showConfirmDialog(
      BuildContext context, String title, Widget prompt,
      {trueText = 'Yes', falseText = 'No'}) async {
    return await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: prompt,
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: Text(trueText),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: Text(falseText),
              )
            ],
          );
        });
  }

  Future<void> _createAccount() async {
    setState(() {
      _isWaiting = true;
    });
    try {
      if (_formKey.currentState!.validate()) {
        String url = _serverUrlController.text;

        bool? acceptedTerms = await showConfirmDialog(
          context,
          "DigiAgriApp Terms of Use",
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "By clicking 'Yes', you agree to the DigiAgriApp Terms of Use.",
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 10),
              Text(
                "Please read the DigiAgriApp Terms of Use before proceeding.",
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 10),
              InkWell(
                onTap: () async {
                  if (!url.endsWith('/')) {
                    url += '/';
                  }
                  String touUrl = url + 'website/termofuse/';
                  if (await canLaunchUrlString(touUrl)) {
                    await launchUrlString(touUrl);
                  } else {
                    throw 'Could not launch $touUrl';
                  }
                },
                child: Text(
                  'DigiAgriApp Terms of Use',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        );
        if (acceptedTerms == null || !acceptedTerms) {
          return;
        }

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
          String? response =
              await FemApi().registerNewUser(url, payload, error);
          if (error.isNotEmpty) {
            String errorString =
                error['error'] ?? AppLocalizations.of(context)!.unknownError;
            await SmashDialogs.showErrorDialog(context, errorString);
          } else {
            var prompt = AppLocalizations.of(context)!
                .accountCreationRequestSentCheckYourEmail;
            if (response != null) {
              prompt = response;
              // check if it contains - {"detail":"User with this email already exists."}
              var map = jsonDecode(response);
              if (map.containsKey('detail')) {
                prompt = map['detail'];
              }
            }
            await SmashDialogs.showInfoDialog(context, prompt);
            Navigator.pop(context);
          }
        } catch (e) {
          await SmashDialogs.showErrorDialog(context, e.toString());
        }
      }
    } finally {
      if (mounted)
        setState(() {
          _isWaiting = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.createAccount)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _serverUrlController,
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.serverUrl),
                validator: (value) {
                  final urlPattern =
                      r'^(https?:\/\/)?[\w\-]+(\.[\w\-]+)+[\w\-\._~:/?#[\]@!\$&()*+,;=.]+$';
                  if (value == null || value.isEmpty) {
                    return AppLocalizations.of(context)!.serverUrlIsRequired;
                  } else if (!RegExp(urlPattern).hasMatch(value)) {
                    return AppLocalizations.of(context)!.enterValidUrl;
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.email),
                keyboardType: TextInputType.emailAddress,
                validator: (value) => value == null || value.isEmpty
                    ? AppLocalizations.of(context)!.emailIsRequired
                    : null,
              ),
              TextFormField(
                controller: _usernameController,
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.username),
                validator: (value) => value == null || value.isEmpty
                    ? AppLocalizations.of(context)!.usernameIsRequired
                    : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.password),
                obscureText: true,
                validator: (value) => value == null || value.isEmpty
                    ? AppLocalizations.of(context)!.passwordIsRequired
                    : null,
              ),
              TextFormField(
                controller: _verifyPasswordController,
                decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.verifyPassword),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppLocalizations.of(context)!
                        .pleaseVerifyYourPassword;
                  } else if (value != _passwordController.text) {
                    return AppLocalizations.of(context)!.passwordsDoNotMatch;
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              SizedBox(height: 20),
              _isWaiting
                  ? SmashCircularProgress()
                  : ElevatedButton(
                      onPressed: _createAccount,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SmashUI.titleText(
                            AppLocalizations.of(context)!.createAccount,
                            bold: true,
                            color: FemColors.mainDecorationsDarker),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
