import 'package:DigiAgriApp/org/digiagriapp/api/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/models.dart';
import 'package:DigiAgriApp/org/digiagriapp/core/utils.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/actions/toolbaractions.dart';
import 'package:DigiAgriApp/org/digiagriapp/widgets/fields/ImageUploadButton.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smashlibs/smashlibs.dart';
import 'package:swipe_image_gallery/swipe_image_gallery.dart';
import 'package:DigiAgriApp/l10n/app_localizations.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

class PlantImagesViewAction extends AbstractToolbarAction {
  @override
  String getName(
    BuildContext context,
  ) {
    return AppLocalizations.of(context)!.images;
  }

  String getFemTabName() {
    return "Images";
  }

  @override
  bool canAddNew() {
    return false;
  }

  @override
  Widget getViewWidget(BuildContext context) {
    FemProjectState projectState =
        Provider.of<FemProjectState>(context, listen: false);
    FemSelectionState selectionState =
        Provider.of<FemSelectionState>(context, listen: false);
    return FutureBuilder(
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return SmashUI.errorWidget(projectSnap.error.toString());
        } else if (projectSnap.connectionState == ConnectionState.none ||
            projectSnap.data == null) {
          return SmashCircularProgress(
              label: AppLocalizations.of(context)!.loadingData);
        }

        Widget widget = projectSnap.data! as Widget;

        return widget;
      },
      future: _getImageWidget(
          context,
          projectState,
          selectionState.farm.id!,
          selectionState.field!,
          selectionState.plant!,
          selectionState.subfield,
          selectionState.row),
    );
  }

  /// Get the data from the server for a given [farmId] and [field] and generate
  /// all widgets from these.
  Future<Widget> _getImageWidget(
    BuildContext context,
    FemProjectState projectState,
    int farmId,
    Field field,
    FieldPlant plant,
    SubField? subfield,
    FieldRow? row,
  ) async {
    var femApi = projectState.getFemApi();
    if (femApi == null) {
      return SmashUI.errorWidget(
          AppLocalizations.of(context)!.unableToConnectToTheServer);
    }

    Map<String, dynamic> errorMap = {};
    // get images
    List<FieldImage> imagesList = await femApi.getPlantImageIds(
        farmId, field.id, plant.id,
        subfieldId: subfield?.id, rowId: row?.id, error: errorMap);

    var token = await femApi.getToken();

    var firstImage;
    if (imagesList.isNotEmpty) {
      var image = imagesList[0];
      var fieldImageUrl =
          femApi.getPlantImageUrl(farmId, field.id, plant.id, image.id);
      firstImage = CachedNetworkImage(
          // height: height * 0.7,
          key: ValueKey(image.id),
          imageUrl: fieldImageUrl,
          placeholder: (context, url) =>
              const Center(child: CircularProgressIndicator()),
          errorWidget: (context, url, error) {
            return Center(
                child: SmashUI.errorWidget(
                    AppLocalizations.of(context)!.unableLoadImageId +
                        "${image.id}"));
          },
          httpHeaders: {
            "Authorization": "TOKEN $token",
          });
    }

    return Stack(
      children: [
        Align(
          alignment: Alignment.center,
          child: InkWell(
            onTap: () {
              if (firstImage != null)
                SwipeImageGallery(
                  context: context,
                  itemBuilder: (context, index) {
                    var image = imagesList[index];
                    var fieldImageUrl =
                        femApi.getFieldImageUrl(farmId, field.id, image.id);

                    return Center(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Expanded(
                            flex: 10,
                            child: CachedNetworkImage(
                                key: ValueKey(image.id),
                                imageUrl: fieldImageUrl,
                                placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator()),
                                errorWidget: (context, url, error) {
                                  return Center(
                                      child: SmashUI.errorWidget(
                                          AppLocalizations.of(context)!
                                                  .unableLoadImageId +
                                              "${image.id}"));
                                },
                                httpHeaders: {
                                  "Authorization": "TOKEN $token",
                                }),
                          ),
                          Expanded(
                              flex: 1,
                              child: FemUI.getChartTitle(
                                  "${image.sensor} / ${image.timestamp}")),
                        ],
                      ),
                    );
                  },
                  backgroundColor: FemColors.mainBackground,
                  itemCount: imagesList.length,
                ).show();
            },
            child: firstImage != null
                ? Hero(
                    tag: 'firstimage',
                    child: firstImage,
                  )
                : Center(
                    child: SmashUI.titleText(
                        AppLocalizations.of(context)!.noDataAvailable)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Align(
            alignment: Alignment.bottomRight,
            child: Row(
              children: [
                FloatingActionButton(
                  onPressed: () async {
                    await FemUI.takeGeneralPicture(context, plant);
                  },
                  child: Icon(
                    MdiIcons.plusCircleOutline,
                    color: FemColors.mainBackground,
                    size: 36,
                  ),
                  tooltip: AppLocalizations.of(context)!.takeFieldPicture,
                ),
                SizedBox(width: 10),
                ImageUploadButton(farmId, field, plant)
              ],
              spacing: 2.0,
            ),
          ),
        )
      ],
    );
  }

  // TextButton makeImageButton(BuildContext context, List<FieldImage> imagesList,
  //     FemApi femApi, int farmId, Field field, String token) {
  //   var imageButton = TextButton(
  //     style: SmashUI.defaultFlatButtonStyle(color: FemColors.mainBackground),
  //     child: Padding(
  //       padding: const EdgeInsets.all(8.0),
  //       child: Text(
  //         "images",
  //         textAlign: TextAlign.center,
  //         overflow: TextOverflow.ellipsis,
  //         style: TextStyle(
  //             color: FemColors.mainBackground,
  //             fontWeight: FontWeight.bold,
  //             fontSize: 22),
  //       ),
  //     ),
  //     onPressed: () {
  //       SwipeImageGallery(
  //         context: context,
  //         itemBuilder: (context, index) {
  //           var image = imagesList[index];
  //           var fieldImageUrl =
  //               femApi.getFieldImageUrl(farmId, field.id, image.id);

  //           var height = ScreenUtilities.getHeight(context);
  //           return Center(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 Expanded(
  //                   flex: 10,
  //                   child: CachedNetworkImage(
  //                       // height: height * 0.7,
  //                       key: ValueKey(image.id),
  //                       imageUrl: fieldImageUrl,
  //                       placeholder: (context, url) =>
  //                           const Center(child: CircularProgressIndicator()),
  //                       errorWidget: (context, url, error) {
  //                         return Center(
  //                             child: SmashUI.errorWidget(
  //                                 "Unable to load image with id: ${image.id}"));
  //                       },
  //                       httpHeaders: {
  //                         "Authorization": "TOKEN $token",
  //                       }),
  //                 ),
  //                 Expanded(
  //                     flex: 1,
  //                     child: FemUI.getChartTitle(
  //                         "${image.sensor} / ${image.timestamp}")),
  //               ],
  //             ),
  //           );
  //         },
  //         backgroundColor: FemColors.mainBackground,
  //         itemCount: imagesList.length,
  //       ).show();
  //     },
  //   );
  //   return imageButton;
  // }
}
