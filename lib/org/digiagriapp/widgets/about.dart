import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/main.dart';
import 'package:flutter/material.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The application information page.
class AboutPage extends StatelessWidget {
  final String _appName = APP_NAME;

  const AboutPage({Key? key}) : super(key: key);

  Future<PackageInfo> _getPackageInfo() {
    return PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    final ScrollController controller = ScrollController();
    final headSupporter = AppLocalizations.of(context)!.fullSupporter;
    final headSourceCode = AppLocalizations.of(context)!.fullSourceCode;
    final aboutDescr1 = AppLocalizations.of(context)!.aboutDescr1;
    final aboutDescr2 = AppLocalizations.of(context)!.aboutDescr2;
    final aboutDescr3 = AppLocalizations.of(context)!.aboutDescr3;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.aboutDigAgriApp),
        leadingWidth: 125,
        leading: Builder(
          builder: (BuildContext context) {
            return Row(
              children: [
                IconButton(
                  onPressed: () async {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FemHomePage(
                            title: APP_NAME,
                          ),
                        ));
                  },
                  icon: const Icon(Icons.home),
                  tooltip: AppLocalizations.of(context)!.goHome,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  tooltip: AppLocalizations.of(context)!.goBack,
                ),
              ],
            );
          },
        ),
      ),
      body: Container(
        padding: SmashUI.defaultPadding(),
        child: FutureBuilder<PackageInfo>(
            future: _getPackageInfo(),
            builder:
                (BuildContext context, AsyncSnapshot<PackageInfo> snapshot) {
              if (snapshot.hasError) {
                return SmashUI.errorWidget(snapshot.error.toString());
              }

              final data = snapshot.data!;
              return ListView(
                children: <Widget>[
                  Markdown(
                      controller: controller,
                      selectable: true,
                      shrinkWrap: true,
                      data: """# **$_appName**"""),
                  Markdown(
                      controller: controller,
                      selectable: true,
                      shrinkWrap: true,
                      data: AppLocalizations.of(context)!.slogan),
                  Markdown(
                    controller: controller,
                    selectable: true,
                    shrinkWrap: true,
                    data: """$aboutDescr1

$aboutDescr2

$aboutDescr3
""",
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
                    title:
                        Text(AppLocalizations.of(context)!.applicationVersion),
                    subtitle: Markdown(
                        controller: controller,
                        selectable: true,
                        shrinkWrap: true,
                        data: data.version),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.license),
                    subtitle: Markdown(
                        controller: controller,
                        selectable: true,
                        shrinkWrap: true,
                        data: AppLocalizations.of(context)!.fullLicense),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.supporter),
                    subtitle: Markdown(
                        controller: controller,
                        selectable: true,
                        shrinkWrap: true,
                        data: """$headSupporter

![Fondazione Edmund Mach logo](assets/fem_logo.png) **Fondazione Edmund Mach**

![Fondazione Valorizzazione Ricerca logo](assets/vrt_logo.png) **Fondazione Valorizzazione Ricerca**
                      """),
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.sourceCode),
                    subtitle: Markdown(
                        controller: controller,
                        selectable: true,
                        shrinkWrap: true,
                        data: headSourceCode),
                    onTap: () async {
                      if (await canLaunchUrlString(
                          "https://gitlab.com/digiagriapp/")) {
                        await launchUrlString(
                            "https://gitlab.com/digiagriapp/");
                      }
                    },
                  ),
                ],
              );
            }),
      ),
    );
  }
}
