import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// The application information page.
class AboutPage extends StatelessWidget {
  final String _appName = APP_NAME;
  final String _version = "0.1.1";

  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String version = _version;
    final ScrollController controller = ScrollController();
    return Scaffold(
      appBar: AppBar(
        title: Text("About $_appName"),
      ),
      body: Container(
        padding: SmashUI.defaultPadding(),
        child: ListView(
          children: <Widget>[
            Markdown(
              controller: controller,
              selectable: true,
              shrinkWrap: true,
              data:
                  """**$_appName** is a multiplatform, mainly designed for mobile, application to manage all information related to agriculture fields.

It is *very versatile* and usable from *small family vegetable gardens* to *large commercial plots*.

**$_appName** is based on robust and well established open source projects.""",
              // onTapLink: (String text, String href, String title) async {
              //   if (await canLaunch(href)) {
              //     await launch(href);
              //   }
              //}
            ),
            // ListTile(
            //   //title: Text(_appName),
            //   subtitle: Text(
            //       "$_appName is a multiplatform app to manage all informations related to agriculture fields. It is very versatile and usable from small family vegetable gardens to large commercial plots. $_appName is based on robust and well established open source projects"),
            // ),
            ListTile(
              title: Text(AppLocalizations.of(context)!.applicationVersion),
              subtitle: Markdown(
                  controller: controller,
                  selectable: true,
                  shrinkWrap: true,
                  data: version),
            ),
            ListTile(
              title: Text(AppLocalizations.of(context)!.license),
              subtitle: Markdown(
                  controller: controller,
                  selectable: true,
                  shrinkWrap: true,
                  data:
                      "**$_appName** is available under the **General Public License, version 3**."),
            ),
            ListTile(
              title: Text(AppLocalizations.of(context)!.supporter),
              subtitle: Markdown(
                  controller: controller,
                  selectable: true,
                  shrinkWrap: true,
                  data: """**$_appName** is developed also with support of:

![Fondazione Edmund Mach logo](assets/fem_logo.png) **Fondazione Edmund Mach**

![Fondazione Valorizzazione Ricerca logo](assets/vrt_logo.png) **Fondazione Valorizzazione Ricerca**
                      """),
            ),
            ListTile(
              title: Text(AppLocalizations.of(context)!.sourceCode),
              subtitle: const Markdown(
                  selectable: true,
                  shrinkWrap: true,
                  data:
                      "You can find the source code in the **DigiAgriApp GitLab project**"),
              onTap: () async {
                if (await canLaunchUrlString(
                    "https://gitlab.com/digiagriapp/")) {
                  await launchUrlString("https://gitlab.com/digiagriapp/");
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
