import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// The application information page.
class AboutPage extends StatelessWidget {
  final String _appName = APP_NAME;
  final String _version = "0.1.0";

  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String version = _version;

    return Scaffold(
      appBar: AppBar(
        title: Text("About $_appName"),
      ),
      body: Container(
        padding: SmashUI.defaultPadding(),
        child: ListView(
          children: <Widget>[
            ListTile(
              //title: Text(_appName),
              subtitle: Text(
                  "$_appName is a multiplatform app to manage all informations related to agriculture fields. It is very versatile and usable from small family vegetable gardens to large commercial plots. $_appName is based on robust and well established open source projects"),
            ),
            ListTile(
              title: const Text("Application version"),
              subtitle: Text(version),
            ),
            ListTile(
              title: const Text("License"),
              subtitle: Text(
                  "$_appName is available under the General Public License, version 3."),
            ),
            ListTile(
              title: const Text("Source Code"),
              subtitle:
                  const Text("Tap here to visit the source code repository"),
              onTap: () async {
                if (await canLaunchUrlString(
                    "https://gitlab.com/digiagriapp/digiagriapp_mobile")) {
                  await launchUrlString(
                      "https://gitlab.com/digiagriapp/digiagriapp_mobile");
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
