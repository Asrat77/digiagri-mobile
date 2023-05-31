// import 'package:digiagriapp/org/digiagriapp/api/models.dart';
// import 'package:digiagriapp/org/digiagriapp/core/FemForms.dart';
// import 'package:digiagriapp/org/digiagriapp/core/GenericFormView.dart';
// import 'package:digiagriapp/org/digiagriapp/core/utils.dart';
// import 'package:digiagriapp/org/digiagriapp/widgets/fields/RowPage.dart';
// import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
// import 'package:flutter/material.dart';
// import 'package:smashlibs/smashlibs.dart';

// class RowsListPage extends StatefulWidget {
//   final int farmId;
//   final Field field;
//   final FieldRow row;
//   const RowsListPage(this.farmId, this.field, this.row, {Key? key})
//       : super(key: key);

//   @override
//   State<RowsListPage> createState() => _RowsListPageState();
// }

// class _RowsListPageState extends State<RowsListPage> {
//   List<Widget> statsWidgets = [];
//   late String title;
//   late bool _isLargeScreen;
//   late double _screenWidth;
//   late int farmId;
//   late int fieldId;
//   late Field field;
//   late FieldRow row;

//   @override
//   void initState() {
//     super.initState();
//     for (MapEntry entry in widget.row.statsMap.entries) {
//       statsWidgets.add(SmashUI.normalText("${entry.key}: ${entry.value}"));
//     }
//     title = widget.row.name;
//     farmId = widget.farmId;
//     field = widget.field;
//     fieldId = field.id;
//     row = widget.row;
//   }

//   @override
//   Widget build(BuildContext context) {
//     _screenWidth = ScreenUtilities.getWidth(context);
//     _isLargeScreen = ScreenUtilities.isLargeScreen(context);
//     var imagesWidth = _screenWidth / FemUI.IMAGES_WIDTH_PERC;
//     var culti = row.currentCulti.split(',')[0];
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 5.0),
//       child: Container(
//         decoration: BoxDecoration(
//             border: Border(
//                 bottom: BorderSide(
//           width: 2,
//           color: FemColors.mainDecorations,
//         ))),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: <Widget>[
//             Expanded(
//               flex: 3,
//               child: ListTile(
//                   contentPadding: const EdgeInsets.all(15),
//                   title: SmashUI.titleText(title,
//                       bold: true,
//                       color: FemColors.mainDecorations,
//                       textAlign: TextAlign.center),
//                   subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         SmashUI.normalText("Current cultivation: $culti"),
//                       ])),
//             ),
//             if (_isLargeScreen)
//               if (statsWidgets.isNotEmpty)
//                 Expanded(
//                   flex: 3,
//                   child: ListTile(
//                     contentPadding: const EdgeInsets.all(15),
//                     title: SmashUI.titleText("Statistics",
//                         bold: true,
//                         color: FemColors.mainDecorations,
//                         textAlign: TextAlign.center),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: statsWidgets,
//                     ),
//                   ),
//                 ),
//             IconButton(
//                 iconSize: imagesWidth / 2.0,
//                 color: FemColors.mainDecorations,
//                 onPressed: () async {
//                   Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) =>
//                             GenericFormView(FemFormNames.ROWS, row.id),
//                         // RowPage(farmId: farmId, field: field, row: row),
//                       ));
//                 },
//                 icon: const Icon(MdiIcons.play))
//           ],
//         ),
//       ),
//     );
//   }
// }
