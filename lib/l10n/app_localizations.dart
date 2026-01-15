import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_sv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('it'),
    Locale('ja'),
    Locale('sv')
  ];

  /// No description provided for @setOperations.
  ///
  /// In en, this message translates to:
  /// **'Set operations'**
  String get setOperations;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get addNew;

  /// No description provided for @uploadNewImage.
  ///
  /// In en, this message translates to:
  /// **'Upload new image'**
  String get uploadNewImage;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @checkingLocationPermission.
  ///
  /// In en, this message translates to:
  /// **'Checking location permission'**
  String get checkingLocationPermission;

  /// No description provided for @locationPermissionHandled.
  ///
  /// In en, this message translates to:
  /// **'Location permission handled'**
  String get locationPermissionHandled;

  /// No description provided for @loadingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Loading preferences'**
  String get loadingPreferences;

  /// No description provided for @preferencesLoaded.
  ///
  /// In en, this message translates to:
  /// **'Preferences loaded'**
  String get preferencesLoaded;

  /// No description provided for @errorWhileGettingLocationPermission.
  ///
  /// In en, this message translates to:
  /// **'Error while getting location permission'**
  String get errorWhileGettingLocationPermission;

  /// No description provided for @errorWhileReadingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Error while reading preferences'**
  String get errorWhileReadingPreferences;

  /// No description provided for @errorWhileEnablingGps.
  ///
  /// In en, this message translates to:
  /// **'Error while enabling GPS'**
  String get errorWhileEnablingGps;

  /// No description provided for @pleaseLoginToTheServerInTheSettingsPageToUseTheApp.
  ///
  /// In en, this message translates to:
  /// **'Please login to the server in the settings page to use the app.'**
  String get pleaseLoginToTheServerInTheSettingsPageToUseTheApp;

  /// No description provided for @goToLogInSettingsPage.
  ///
  /// In en, this message translates to:
  /// **'Go to log in settings page'**
  String get goToLogInSettingsPage;

  /// No description provided for @registerNewUser.
  ///
  /// In en, this message translates to:
  /// **'Register a new user'**
  String get registerNewUser;

  /// No description provided for @enablingGps.
  ///
  /// In en, this message translates to:
  /// **'Enabling GPS'**
  String get enablingGps;

  /// No description provided for @gpsEnabled.
  ///
  /// In en, this message translates to:
  /// **'GPS enabled'**
  String get gpsEnabled;

  /// No description provided for @loadingData.
  ///
  /// In en, this message translates to:
  /// **'Loading data...'**
  String get loadingData;

  /// No description provided for @unableToConnectToTheServer.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server'**
  String get unableToConnectToTheServer;

  /// No description provided for @clickOnTheLeafIconToSelectPlants.
  ///
  /// In en, this message translates to:
  /// **'Click on the leaf icon to select plants'**
  String get clickOnTheLeafIconToSelectPlants;

  /// No description provided for @addMultipleObservations.
  ///
  /// In en, this message translates to:
  /// **'Add Multiple Observations'**
  String get addMultipleObservations;

  /// No description provided for @addObservationToPlants.
  ///
  /// In en, this message translates to:
  /// **'Add Observation to Selected Plants'**
  String get addObservationToPlants;

  /// No description provided for @addMultipleOperations.
  ///
  /// In en, this message translates to:
  /// **'Add Multiple Operations'**
  String get addMultipleOperations;

  /// No description provided for @addOperationToPlants.
  ///
  /// In en, this message translates to:
  /// **'Add Operation to Selected Plants'**
  String get addOperationToPlants;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found'**
  String get noDataFound;

  /// No description provided for @loadingMapData.
  ///
  /// In en, this message translates to:
  /// **'Loading map data...'**
  String get loadingMapData;

  /// No description provided for @savingData.
  ///
  /// In en, this message translates to:
  /// **'Saving data...'**
  String get savingData;

  /// Error message when field, plant, or pole data fails to load
  ///
  /// In en, this message translates to:
  /// **'Error loading field/plant/pole data: {error}'**
  String errorLoadingFieldPlantPoleData(String error);

  /// Error message when the map view fails to build
  ///
  /// In en, this message translates to:
  /// **'Error building map view: {error}'**
  String errorBuildingMapView(String error);

  /// Generic error message when data loading fails
  ///
  /// In en, this message translates to:
  /// **'Error loading data: {error}'**
  String errorLoadingData(String error);

  /// Log message when the specified observer user cannot be found
  ///
  /// In en, this message translates to:
  /// **'Observer user not found: {username}'**
  String observerUserNotFound(String username);

  /// Text shown while an observation is being added/saved.
  ///
  /// In en, this message translates to:
  /// **'Adding observation...'**
  String get addingObservation;

  /// No description provided for @plantUploadError.
  ///
  /// In en, this message translates to:
  /// **'Plant upload error'**
  String get plantUploadError;

  /// No description provided for @rowUploadError.
  ///
  /// In en, this message translates to:
  /// **'Row upload error'**
  String get rowUploadError;

  /// No description provided for @machineryUploadError.
  ///
  /// In en, this message translates to:
  /// **'Machinery upload error'**
  String get machineryUploadError;

  /// No description provided for @operationUploadError.
  ///
  /// In en, this message translates to:
  /// **'Operation upload error'**
  String get operationUploadError;

  /// No description provided for @treatmentUploadError.
  ///
  /// In en, this message translates to:
  /// **'Treatment upload error'**
  String get treatmentUploadError;

  /// No description provided for @irrigationUploadError.
  ///
  /// In en, this message translates to:
  /// **'Irrigation upload error'**
  String get irrigationUploadError;

  /// No description provided for @materialUploadError.
  ///
  /// In en, this message translates to:
  /// **'Material upload error'**
  String get materialUploadError;

  /// No description provided for @fieldUploadError.
  ///
  /// In en, this message translates to:
  /// **'Field upload error'**
  String get fieldUploadError;

  /// No description provided for @subfieldUploadError.
  ///
  /// In en, this message translates to:
  /// **'Subfield upload error'**
  String get subfieldUploadError;

  /// No description provided for @observationUploadError.
  ///
  /// In en, this message translates to:
  /// **'Observation upload error'**
  String get observationUploadError;

  /// No description provided for @measureUploadError.
  ///
  /// In en, this message translates to:
  /// **'Measure upload error'**
  String get measureUploadError;

  /// No description provided for @unableToRetrieveRowOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve row of id'**
  String get unableToRetrieveRowOfId;

  /// No description provided for @unableToRetrievePlantOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve plant of id'**
  String get unableToRetrievePlantOfId;

  /// No description provided for @unableToRetrieveMachineryOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve machinery of id'**
  String get unableToRetrieveMachineryOfId;

  /// No description provided for @unableToRetrieveOperationOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve operation of id'**
  String get unableToRetrieveOperationOfId;

  /// No description provided for @unableToRetrieveTreatmentOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve treatment of id'**
  String get unableToRetrieveTreatmentOfId;

  /// No description provided for @unableToRetrieveMaterialOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve material of id'**
  String get unableToRetrieveMaterialOfId;

  /// No description provided for @unableToRetrieveIrrigationOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve irrigation of id'**
  String get unableToRetrieveIrrigationOfId;

  /// No description provided for @unableToRetrieveFieldOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve field of id'**
  String get unableToRetrieveFieldOfId;

  /// No description provided for @unableToRetrieveSubfieldOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve subfield of id'**
  String get unableToRetrieveSubfieldOfId;

  /// No description provided for @unableToRetrieveEvidenceOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve experiment of id'**
  String get unableToRetrieveEvidenceOfId;

  /// No description provided for @unableToRetrieveObservationOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve observation of id'**
  String get unableToRetrieveObservationOfId;

  /// No description provided for @unableToRetrieveMeasureOfId.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve measure of id'**
  String get unableToRetrieveMeasureOfId;

  /// No description provided for @clickOnTheLeafIconToReportDeadPlants.
  ///
  /// In en, this message translates to:
  /// **'Click on the leaf icon to change material or assign death'**
  String get clickOnTheLeafIconToReportDeadPlants;

  /// No description provided for @reportPlantDeaths.
  ///
  /// In en, this message translates to:
  /// **'Change material or assign death to plants'**
  String get reportPlantDeaths;

  /// No description provided for @plantsSuccessfullyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Plants successfully deleted'**
  String get plantsSuccessfullyDeleted;

  /// No description provided for @addMultipleMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Add multiple measurements'**
  String get addMultipleMeasurements;

  /// No description provided for @chooseYourBackgroundMaps.
  ///
  /// In en, this message translates to:
  /// **'Choose your background maps'**
  String get chooseYourBackgroundMaps;

  /// No description provided for @addCustomMap.
  ///
  /// In en, this message translates to:
  /// **'Add custom map'**
  String get addCustomMap;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @subdomains.
  ///
  /// In en, this message translates to:
  /// **'Subdomains'**
  String get subdomains;

  /// No description provided for @subdomainsHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter the subdomains separated by commas'**
  String get subdomainsHelper;

  /// No description provided for @layers.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get layers;

  /// No description provided for @layersHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter the layers separated by commas'**
  String get layersHelper;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @addMeasurementsToPlant.
  ///
  /// In en, this message translates to:
  /// **'Add measurements to plant'**
  String get addMeasurementsToPlant;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutDigAgriApp.
  ///
  /// In en, this message translates to:
  /// **'About DigiAgriApp'**
  String get aboutDigAgriApp;

  /// No description provided for @aboutDescr1.
  ///
  /// In en, this message translates to:
  /// **'**DigiAgriApp** is a multiplatform, mainly designed for mobile, application to manage all information related to agriculture fields.'**
  String get aboutDescr1;

  /// No description provided for @aboutDescr2.
  ///
  /// In en, this message translates to:
  /// **'It is *very versatile* and usable from *small family vegetable gardens* to *large commercial plots* through to *complex experimental fields*.'**
  String get aboutDescr2;

  /// No description provided for @aboutDescr3.
  ///
  /// In en, this message translates to:
  /// **'**DigiAgriApp** is based on robust and well established open source projects.'**
  String get aboutDescr3;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get anErrorOccurred;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @slogan.
  ///
  /// In en, this message translates to:
  /// **'## The FOSS application to monitor your agriculture field'**
  String get slogan;

  /// No description provided for @applicationVersion.
  ///
  /// In en, this message translates to:
  /// **'Application version'**
  String get applicationVersion;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @fullLicense.
  ///
  /// In en, this message translates to:
  /// **'**DigiAgriApp** is available under the **General Public License, version 3**.'**
  String get fullLicense;

  /// No description provided for @supporter.
  ///
  /// In en, this message translates to:
  /// **'Supporter'**
  String get supporter;

  /// No description provided for @fullSupporter.
  ///
  /// In en, this message translates to:
  /// **'**DigiAgriApp** is developed also with support of'**
  String get fullSupporter;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @fullSourceCode.
  ///
  /// In en, this message translates to:
  /// **'You can find the source code in the **DigiAgriApp GitLab project**'**
  String get fullSourceCode;

  /// No description provided for @chooseTheChartToShow.
  ///
  /// In en, this message translates to:
  /// **'Choose the chart to show'**
  String get chooseTheChartToShow;

  /// No description provided for @serverSettings.
  ///
  /// In en, this message translates to:
  /// **'Server settings'**
  String get serverSettings;

  /// No description provided for @serverConfigurationAndLogIn.
  ///
  /// In en, this message translates to:
  /// **'Server configuration and log in'**
  String get serverConfigurationAndLogIn;

  /// No description provided for @visualizationSettings.
  ///
  /// In en, this message translates to:
  /// **'Visualization settings'**
  String get visualizationSettings;

  /// No description provided for @appVisualizationSettings.
  ///
  /// In en, this message translates to:
  /// **'App visualization settings'**
  String get appVisualizationSettings;

  /// No description provided for @digiAgriAppServerLogin.
  ///
  /// In en, this message translates to:
  /// **'DigiAgriApp server log in'**
  String get digiAgriAppServerLogin;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// No description provided for @serverUrlError.
  ///
  /// In en, this message translates to:
  /// **'Server URL needs to starts with either HTTP or HTTPS'**
  String get serverUrlError;

  /// No description provided for @serverUrlIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Server URL is required'**
  String get serverUrlIsRequired;

  /// No description provided for @enterValidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid URL'**
  String get enterValidUrl;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Username is required'**
  String get usernameIsRequired;

  /// No description provided for @emailIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailIsRequired;

  /// No description provided for @serverUsername.
  ///
  /// In en, this message translates to:
  /// **'Server username'**
  String get serverUsername;

  /// No description provided for @enterValidUsername.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid username'**
  String get enterValidUsername;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordIsRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get passwordIsRequired;

  /// No description provided for @enterValidPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid password'**
  String get enterValidPassword;

  /// No description provided for @serverPassword.
  ///
  /// In en, this message translates to:
  /// **'Server password'**
  String get serverPassword;

  /// No description provided for @verifyPassword.
  ///
  /// In en, this message translates to:
  /// **'Verify Password'**
  String get verifyPassword;

  /// No description provided for @pleaseVerifyYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Please verify your password'**
  String get pleaseVerifyYourPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @notConnectedLogIn.
  ///
  /// In en, this message translates to:
  /// **'You are not connected, please log in'**
  String get notConnectedLogIn;

  /// No description provided for @lastValidConnectionAt.
  ///
  /// In en, this message translates to:
  /// **'Last valid connection at'**
  String get lastValidConnectionAt;

  /// No description provided for @chooseVisualizationDays.
  ///
  /// In en, this message translates to:
  /// **'Choose the number of days for data visualization'**
  String get chooseVisualizationDays;

  /// No description provided for @enterDaysNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter days number'**
  String get enterDaysNumber;

  /// No description provided for @showPlantsInTheFieldMap.
  ///
  /// In en, this message translates to:
  /// **'Show plants in the field map'**
  String get showPlantsInTheFieldMap;

  /// No description provided for @showPlantsInTheSubfieldMap.
  ///
  /// In en, this message translates to:
  /// **'Show plants in the subfield map'**
  String get showPlantsInTheSubfieldMap;

  /// No description provided for @showRowsInTheFieldMap.
  ///
  /// In en, this message translates to:
  /// **'Show row in the field map'**
  String get showRowsInTheFieldMap;

  /// No description provided for @showPlantsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checked show all the plants in the field map, this could require more time if the plants are several thousands'**
  String get showPlantsSubtitle;

  /// No description provided for @showRowsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checked show all the row in the field map'**
  String get showRowsSubtitle;

  /// No description provided for @showPlantsSubfieldSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checked show all the plants in the subfield map, this could require more time if the plants are several thousands'**
  String get showPlantsSubfieldSubtitle;

  /// No description provided for @showAllCharts.
  ///
  /// In en, this message translates to:
  /// **'Show all charts'**
  String get showAllCharts;

  /// No description provided for @showAllChartsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checked show all possible charts, unchecked show only one chart per time selectable by dropdown'**
  String get showAllChartsSubtitle;

  /// No description provided for @expandAllCollapsiblePanels.
  ///
  /// In en, this message translates to:
  /// **'Expand all collapsible panels'**
  String get expandAllCollapsiblePanels;

  /// No description provided for @chooseTypeOfBandData.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of band data'**
  String get chooseTypeOfBandData;

  /// No description provided for @chooseTypeOfSensor.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of sensor for your camera'**
  String get chooseTypeOfSensor;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @unableToLoadViewFor.
  ///
  /// In en, this message translates to:
  /// **'Unable to load view for'**
  String get unableToLoadViewFor;

  /// No description provided for @unabletoLoadData.
  ///
  /// In en, this message translates to:
  /// **'Unable to load data'**
  String get unabletoLoadData;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @clickOnAFieldToOpenIt.
  ///
  /// In en, this message translates to:
  /// **'Click on a field to view its details'**
  String get clickOnAFieldToOpenIt;

  /// No description provided for @clickOnASubfieldToOpenIt.
  ///
  /// In en, this message translates to:
  /// **'Click on a subfield to view its details'**
  String get clickOnASubfieldToOpenIt;

  /// No description provided for @assignLabelPlant.
  ///
  /// In en, this message translates to:
  /// **'Assign label to plant'**
  String get assignLabelPlant;

  /// No description provided for @addMultipleLabels.
  ///
  /// In en, this message translates to:
  /// **'Add multiple labels'**
  String get addMultipleLabels;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map view'**
  String get mapView;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get farmName;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Field name'**
  String get fieldName;

  /// No description provided for @subfieldName.
  ///
  /// In en, this message translates to:
  /// **'Subfield name'**
  String get subfieldName;

  /// No description provided for @rowName.
  ///
  /// In en, this message translates to:
  /// **'Row name'**
  String get rowName;

  /// No description provided for @plantName.
  ///
  /// In en, this message translates to:
  /// **'Plant name'**
  String get plantName;

  /// No description provided for @plantLabel.
  ///
  /// In en, this message translates to:
  /// **'Plant label'**
  String get plantLabel;

  /// No description provided for @soil.
  ///
  /// In en, this message translates to:
  /// **'Soil'**
  String get soil;

  /// No description provided for @management.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get management;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area (m²)'**
  String get area;

  /// No description provided for @length.
  ///
  /// In en, this message translates to:
  /// **'Length (m)'**
  String get length;

  /// No description provided for @position.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get position;

  /// No description provided for @lat.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get lat;

  /// No description provided for @lon.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get lon;

  /// No description provided for @activeMaterials.
  ///
  /// In en, this message translates to:
  /// **'Active materials'**
  String get activeMaterials;

  /// No description provided for @activeMaterial.
  ///
  /// In en, this message translates to:
  /// **'Active material'**
  String get activeMaterial;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @editField.
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get editField;

  /// No description provided for @editSubfield.
  ///
  /// In en, this message translates to:
  /// **'Edit subfield'**
  String get editSubfield;

  /// No description provided for @editRow.
  ///
  /// In en, this message translates to:
  /// **'Edit row'**
  String get editRow;

  /// No description provided for @editPlant.
  ///
  /// In en, this message translates to:
  /// **'Edit plant'**
  String get editPlant;

  /// No description provided for @editExperiment.
  ///
  /// In en, this message translates to:
  /// **'Edit experiment'**
  String get editExperiment;

  /// No description provided for @itIsNotYetPossibleToUploadImagesFromDesktop.
  ///
  /// In en, this message translates to:
  /// **'It is not yet possible to upload images from desktop'**
  String get itIsNotYetPossibleToUploadImagesFromDesktop;

  /// No description provided for @aSensorForThisDeviceCouldNotBeCreatedOnTheServer.
  ///
  /// In en, this message translates to:
  /// **'A sensor for this device could not be created on the server.'**
  String get aSensorForThisDeviceCouldNotBeCreatedOnTheServer;

  /// No description provided for @pleaseSetTheBandBata.
  ///
  /// In en, this message translates to:
  /// **'Please set the band data'**
  String get pleaseSetTheBandBata;

  /// No description provided for @couldNotUploadPictureToServer.
  ///
  /// In en, this message translates to:
  /// **'Could not upload picture to server.'**
  String get couldNotUploadPictureToServer;

  /// No description provided for @couldNotTakePictureFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Could not take picture from gallery'**
  String get couldNotTakePictureFromGallery;

  /// No description provided for @noDatafunctionAvailableForType.
  ///
  /// In en, this message translates to:
  /// **'No DataFunction available for type:'**
  String get noDatafunctionAvailableForType;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'from'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get to;

  /// No description provided for @row.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get row;

  /// No description provided for @sampling.
  ///
  /// In en, this message translates to:
  /// **'Sampling'**
  String get sampling;

  /// No description provided for @images.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get images;

  /// No description provided for @machineries.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get machineries;

  /// No description provided for @charts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get charts;

  /// No description provided for @rows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get rows;

  /// No description provided for @materials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get materials;

  /// No description provided for @irrigations.
  ///
  /// In en, this message translates to:
  /// **'Irrigations'**
  String get irrigations;

  /// No description provided for @irrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get irrigation;

  /// No description provided for @plants.
  ///
  /// In en, this message translates to:
  /// **'Plants'**
  String get plants;

  /// No description provided for @plant.
  ///
  /// In en, this message translates to:
  /// **'Plant'**
  String get plant;

  /// No description provided for @subfields.
  ///
  /// In en, this message translates to:
  /// **'Subfields'**
  String get subfields;

  /// No description provided for @operations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get operations;

  /// No description provided for @treatments.
  ///
  /// In en, this message translates to:
  /// **'Treatments'**
  String get treatments;

  /// No description provided for @experiments.
  ///
  /// In en, this message translates to:
  /// **'Experiments'**
  String get experiments;

  /// No description provided for @observations.
  ///
  /// In en, this message translates to:
  /// **'Observations'**
  String get observations;

  /// No description provided for @thesis.
  ///
  /// In en, this message translates to:
  /// **'Thesis'**
  String get thesis;

  /// No description provided for @thesisPlant.
  ///
  /// In en, this message translates to:
  /// **'Label for plant'**
  String get thesisPlant;

  /// No description provided for @measures.
  ///
  /// In en, this message translates to:
  /// **'Measures'**
  String get measures;

  /// No description provided for @fieldsList.
  ///
  /// In en, this message translates to:
  /// **'Fields list'**
  String get fieldsList;

  /// No description provided for @machines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get machines;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @deadPlant.
  ///
  /// In en, this message translates to:
  /// **'Dead plant'**
  String get deadPlant;

  /// No description provided for @noMaterial.
  ///
  /// In en, this message translates to:
  /// **'No material'**
  String get noMaterial;

  /// No description provided for @experiment.
  ///
  /// In en, this message translates to:
  /// **'Experiment'**
  String get experiment;

  /// No description provided for @operation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get operation;

  /// No description provided for @observation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get observation;

  /// No description provided for @treatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get treatment;

  /// No description provided for @material.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get material;

  /// No description provided for @measure.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get measure;

  /// No description provided for @subfield.
  ///
  /// In en, this message translates to:
  /// **'SubField'**
  String get subfield;

  /// No description provided for @field.
  ///
  /// In en, this message translates to:
  /// **'Field'**
  String get field;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @machinery.
  ///
  /// In en, this message translates to:
  /// **'Machinery'**
  String get machinery;

  /// No description provided for @detectInsect.
  ///
  /// In en, this message translates to:
  /// **'Detect insect on sticky trap'**
  String get detectInsect;

  /// No description provided for @noCameraFound.
  ///
  /// In en, this message translates to:
  /// **'No camera found'**
  String get noCameraFound;

  /// No description provided for @noImageTaken.
  ///
  /// In en, this message translates to:
  /// **'No image was taken'**
  String get noImageTaken;

  /// No description provided for @noMessageAvailable.
  ///
  /// In en, this message translates to:
  /// **'No message available'**
  String get noMessageAvailable;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;

  /// No description provided for @detectInsectImageUpload.
  ///
  /// In en, this message translates to:
  /// **'Detect insect image upload'**
  String get detectInsectImageUpload;

  /// No description provided for @uploadingImage.
  ///
  /// In en, this message translates to:
  /// **'Uploading image...'**
  String get uploadingImage;

  /// No description provided for @imageUploadedNoResponse.
  ///
  /// In en, this message translates to:
  /// **'Image uploaded, but no response from server.'**
  String get imageUploadedNoResponse;

  /// No description provided for @unableLoadImageId.
  ///
  /// In en, this message translates to:
  /// **'Unable to load image with id:'**
  String get unableLoadImageId;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @enterEditMode.
  ///
  /// In en, this message translates to:
  /// **'Enter edit mode'**
  String get enterEditMode;

  /// No description provided for @stillEditingGeometry.
  ///
  /// In en, this message translates to:
  /// **'You are still editing a geometry.'**
  String get stillEditingGeometry;

  /// No description provided for @pleaseFinishEditingBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Please finish editing before saving.'**
  String get pleaseFinishEditingBeforeSaving;

  /// No description provided for @unableGetToken.
  ///
  /// In en, this message translates to:
  /// **'Unable to get token.'**
  String get unableGetToken;

  /// No description provided for @pleaseFillNecessaryParametersLogin.
  ///
  /// In en, this message translates to:
  /// **'Please fill the necessary parameters to login.'**
  String get pleaseFillNecessaryParametersLogin;

  /// No description provided for @cameraSettings.
  ///
  /// In en, this message translates to:
  /// **'Camera Settings'**
  String get cameraSettings;

  /// No description provided for @configureCameraSettings.
  ///
  /// In en, this message translates to:
  /// **'Configure camera settings'**
  String get configureCameraSettings;

  /// No description provided for @addDeviceSensor.
  ///
  /// In en, this message translates to:
  /// **'ADD DEVICE AS SENSOR'**
  String get addDeviceSensor;

  /// No description provided for @doYouWantLoadImages.
  ///
  /// In en, this message translates to:
  /// **'Do you want to use your device to load images? In that case your device will be configured as a sensor.'**
  String get doYouWantLoadImages;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get resolution;

  /// No description provided for @cameraResolution.
  ///
  /// In en, this message translates to:
  /// **'The camera resolution'**
  String get cameraResolution;

  /// No description provided for @frame.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get frame;

  /// No description provided for @width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @widthNeedsToBeInteger.
  ///
  /// In en, this message translates to:
  /// **'The width needs to be an integer'**
  String get widthNeedsToBeInteger;

  /// No description provided for @heightNeedsToBeInteger.
  ///
  /// In en, this message translates to:
  /// **'The height needs to be an integer'**
  String get heightNeedsToBeInteger;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @accountCreationRequestSentCheckYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Account creation request sent, please check your email for further instructions.'**
  String get accountCreationRequestSentCheckYourEmail;

  /// No description provided for @couldNotLoadSubfieldGeometry.
  ///
  /// In en, this message translates to:
  /// **'Could not load subfield geometry.'**
  String get couldNotLoadSubfieldGeometry;

  /// No description provided for @showFarmInfo.
  ///
  /// In en, this message translates to:
  /// **'Show Farm Info'**
  String get showFarmInfo;

  /// No description provided for @noFormAvailable.
  ///
  /// In en, this message translates to:
  /// **'No form available for name '**
  String get noFormAvailable;

  /// No description provided for @showAllInformation.
  ///
  /// In en, this message translates to:
  /// **'Show all the information related to elements.'**
  String get showAllInformation;

  /// No description provided for @showAllInformationAlsoDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Checked show all the information related to elements, also the already duplicated ones (like farm or field for a plant).'**
  String get showAllInformationAlsoDuplicated;

  /// No description provided for @allowMapRotation.
  ///
  /// In en, this message translates to:
  /// **'Allow map rotation (experimental)'**
  String get allowMapRotation;

  /// No description provided for @imageSuccessfullyUploaded.
  ///
  /// In en, this message translates to:
  /// **'Image successfully uploaded.'**
  String get imageSuccessfullyUploaded;

  /// No description provided for @savedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Data saved successfully.'**
  String get savedSuccessfully;

  /// No description provided for @couldNotGetCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Could not get current location.'**
  String get couldNotGetCurrentLocation;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionsDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions denied.'**
  String get locationPermissionsDenied;

  /// No description provided for @locationPermissionsPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions permanently denied.'**
  String get locationPermissionsPermanentlyDenied;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to farms\' list'**
  String get goHome;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go to previous page'**
  String get goBack;

  /// No description provided for @navigationAllPlants.
  ///
  /// In en, this message translates to:
  /// **'All plants'**
  String get navigationAllPlants;

  /// No description provided for @navigationNamedPlants.
  ///
  /// In en, this message translates to:
  /// **'Named plants'**
  String get navigationNamedPlants;

  /// No description provided for @legend.
  ///
  /// In en, this message translates to:
  /// **'Legend'**
  String get legend;

  /// No description provided for @colorBy.
  ///
  /// In en, this message translates to:
  /// **'Color by'**
  String get colorBy;

  /// No description provided for @labelClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get labelClassic;

  /// No description provided for @labelMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get labelMaterials;

  /// No description provided for @loadingMap.
  ///
  /// In en, this message translates to:
  /// **'Loading map...'**
  String get loadingMap;

  /// No description provided for @errorBuildingView.
  ///
  /// In en, this message translates to:
  /// **'Error building view'**
  String get errorBuildingView;

  /// No description provided for @assignMaterialTo.
  ///
  /// In en, this message translates to:
  /// **'Assign material to'**
  String get assignMaterialTo;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @selectAPlantOnTheMapToAssignMaterial.
  ///
  /// In en, this message translates to:
  /// **'Select a plant on the map to assign material'**
  String get selectAPlantOnTheMapToAssignMaterial;

  /// No description provided for @assignMaterialToAllSelected.
  ///
  /// In en, this message translates to:
  /// **'Assign material to all selected'**
  String get assignMaterialToAllSelected;

  /// No description provided for @materialsSuccessfullyAssigned.
  ///
  /// In en, this message translates to:
  /// **'Materials assigned successfully.'**
  String get materialsSuccessfullyAssigned;

  /// No description provided for @loadingMaterials.
  ///
  /// In en, this message translates to:
  /// **'Loading materials...'**
  String get loadingMaterials;

  /// No description provided for @errorLoadingMaterials.
  ///
  /// In en, this message translates to:
  /// **'Error loading materials'**
  String get errorLoadingMaterials;

  /// No description provided for @plantsSelectedLowercase.
  ///
  /// In en, this message translates to:
  /// **'plants selected'**
  String get plantsSelectedLowercase;

  /// No description provided for @reviewPendingAssignmentsBelowOrSelectMorePlantsOnMap.
  ///
  /// In en, this message translates to:
  /// **'Review pending assignments below or select more plants on the map.'**
  String get reviewPendingAssignmentsBelowOrSelectMorePlantsOnMap;

  /// No description provided for @selectPlantsOnMapToAssignMaterial.
  ///
  /// In en, this message translates to:
  /// **'Select plants on the map to assign material'**
  String get selectPlantsOnMapToAssignMaterial;

  /// No description provided for @pleaseSelectPlantsOnTheMapFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select plants on the map first.'**
  String get pleaseSelectPlantsOnTheMapFirst;

  /// No description provided for @assignMaterialToNSelectedPlants.
  ///
  /// In en, this message translates to:
  /// **'Assign material to {count} selected plants.'**
  String assignMaterialToNSelectedPlants(Object count);

  /// No description provided for @pendingAssignments.
  ///
  /// In en, this message translates to:
  /// **'Pending assignments'**
  String get pendingAssignments;

  /// No description provided for @removeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Remove assignment'**
  String get removeAssignment;

  /// No description provided for @saveMaterialAssignments.
  ///
  /// In en, this message translates to:
  /// **'Save material assignments'**
  String get saveMaterialAssignments;

  /// No description provided for @materialAssignmentsSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Material assignments saved successfully.'**
  String get materialAssignmentsSavedSuccessfully;

  /// No description provided for @errorSavingSomeMaterialAssignments.
  ///
  /// In en, this message translates to:
  /// **'Error saving some material assignments.'**
  String get errorSavingSomeMaterialAssignments;

  /// No description provided for @chooseAMaterial.
  ///
  /// In en, this message translates to:
  /// **'Choose a material'**
  String get chooseAMaterial;

  /// No description provided for @errorProcessingSomeAssignments.
  ///
  /// In en, this message translates to:
  /// **'Error processing some assignments.'**
  String get errorProcessingSomeAssignments;

  /// No description provided for @plantsReportedDeadAndMaterialsAssignedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Plants reported dead and materials assigned successfully.'**
  String get plantsReportedDeadAndMaterialsAssignedSuccessfully;

  /// No description provided for @reportDeathsAndAssignMaterials.
  ///
  /// In en, this message translates to:
  /// **'Report deaths and assign materials'**
  String get reportDeathsAndAssignMaterials;

  /// No description provided for @assignLabelFromFile.
  ///
  /// In en, this message translates to:
  /// **'Assign Labels from File'**
  String get assignLabelFromFile;

  /// No description provided for @uploadCSV.
  ///
  /// In en, this message translates to:
  /// **'Upload CSV File'**
  String get uploadCSV;

  /// No description provided for @processLabels.
  ///
  /// In en, this message translates to:
  /// **'Process Labels'**
  String get processLabels;

  /// No description provided for @fileSelectedPrefix.
  ///
  /// In en, this message translates to:
  /// **'File:'**
  String get fileSelectedPrefix;

  /// No description provided for @rowsFoundInCSV.
  ///
  /// In en, this message translates to:
  /// **'rows found.'**
  String get rowsFoundInCSV;

  /// No description provided for @noFileSelectedPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a CSV file to begin.'**
  String get noFileSelectedPrompt;

  /// No description provided for @parsingCSV.
  ///
  /// In en, this message translates to:
  /// **'Parsing CSV...'**
  String get parsingCSV;

  /// No description provided for @processingLabelsMessage.
  ///
  /// In en, this message translates to:
  /// **'Processing labels...'**
  String get processingLabelsMessage;

  /// No description provided for @labelsAssignedSuccessfullyFromFile.
  ///
  /// In en, this message translates to:
  /// **'Labels assigned successfully from file.'**
  String get labelsAssignedSuccessfullyFromFile;

  /// No description provided for @errorAssigningLabelsFromFile.
  ///
  /// In en, this message translates to:
  /// **'Error assigning labels from file.'**
  String get errorAssigningLabelsFromFile;

  /// No description provided for @errorParsingCSVFile.
  ///
  /// In en, this message translates to:
  /// **'Error parsing CSV file.'**
  String get errorParsingCSVFile;

  /// No description provided for @invalidCSVFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid CSV format. Expected columns: label, thesis, experiment.'**
  String get invalidCSVFormat;

  /// No description provided for @noDataToProcess.
  ///
  /// In en, this message translates to:
  /// **'No data to process.'**
  String get noDataToProcess;

  /// Message telling the user to select a plant before proceeding.
  ///
  /// In en, this message translates to:
  /// **'Please select a plant first.'**
  String get selectAPlantFirst;

  /// Error message when an operation requires a farm to be selected, but it's not.
  ///
  /// In en, this message translates to:
  /// **'Farm not selected.'**
  String get farmNotSelected;

  /// Error message when fetching the list of experiments fails.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch experiments list.'**
  String get errorFetchingExperimentsList;

  /// Error message when a specific experiment cannot be found.
  ///
  /// In en, this message translates to:
  /// **'Experiment not found: {experimentName}'**
  String experimentNotFound(String experimentName);

  /// Prefix for the title indicating the list of thesis plants related to a specific CSV item.
  ///
  /// In en, this message translates to:
  /// **'Thesis Plants for'**
  String get thesisPlantsForPrefix;

  /// No description provided for @assignmentRemoved.
  ///
  /// In en, this message translates to:
  /// **'Assignment removed successfully.'**
  String get assignmentRemoved;

  /// No description provided for @copyMaterial.
  ///
  /// In en, this message translates to:
  /// **'Copy material'**
  String get copyMaterial;

  /// No description provided for @noPlantsFound.
  ///
  /// In en, this message translates to:
  /// **'No plants found.'**
  String get noPlantsFound;

  /// No description provided for @pleaseSelectAFieldFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select a field first.'**
  String get pleaseSelectAFieldFirst;

  /// No description provided for @confirmCopy.
  ///
  /// In en, this message translates to:
  /// **'Confirm Copy'**
  String get confirmCopy;

  /// No description provided for @confirmCopyMaterial.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to copy the material from plant with ID {fromPlant} to plant with ID {toPlant}?'**
  String confirmCopyMaterial(Object fromPlant, Object toPlant);

  /// No description provided for @confirmCopyMaterialById.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to copy the material from plant with ID {fromPlant} to plant with ID {toPlant}?'**
  String confirmCopyMaterialById(Object fromPlant, Object toPlant);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @noActiveMaterialsToCopy.
  ///
  /// In en, this message translates to:
  /// **'The selected plant has no active materials to copy.'**
  String get noActiveMaterialsToCopy;

  /// No description provided for @errorRetrievingMaterials.
  ///
  /// In en, this message translates to:
  /// **'Error retrieving materials: {error}'**
  String errorRetrievingMaterials(Object error);

  /// No description provided for @materialNotFound.
  ///
  /// In en, this message translates to:
  /// **'Could not find material with name: {materialName}'**
  String materialNotFound(Object materialName);

  /// No description provided for @errorCopyingMaterial.
  ///
  /// In en, this message translates to:
  /// **'Error copying material: {error}'**
  String errorCopyingMaterial(Object error);

  /// No description provided for @materialCopiedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Material copied successfully'**
  String get materialCopiedSuccessfully;

  /// No description provided for @moveLabels.
  ///
  /// In en, this message translates to:
  /// **'Move Labels'**
  String get moveLabels;

  /// No description provided for @moveLabelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Move Label'**
  String get moveLabelDialogTitle;

  /// Confirmation message asking user to confirm label move operation, now includes label and both plant IDs.
  ///
  /// In en, this message translates to:
  /// **'Do you want to move the label \"{label}\" from plant with ID \"{sourcePlantId}\" to plant with ID \"{targetPlantId}\"?'**
  String moveLabelConfirmationMessage(String label, String sourcePlantId,
      String targetPlantId, Object sourceLabel, Object targetLabel);

  /// Confirmation message shown after label move is confirmed
  ///
  /// In en, this message translates to:
  /// **'Label move from \"{sourceLabel}\" to \"{targetLabel}\" confirmed'**
  String labelMoveConfirmed(String sourceLabel, String targetLabel);

  /// Message shown when processing labels for multiple plants
  ///
  /// In en, this message translates to:
  /// **'Processing labels for {plantCount} plants...'**
  String processingLabelsForPlants(int plantCount);

  /// No description provided for @addAndEditLabel.
  ///
  /// In en, this message translates to:
  /// **'Add and edit Label'**
  String get addAndEditLabel;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Label'**
  String get addLabel;

  /// No description provided for @toggleSelectionPanel.
  ///
  /// In en, this message translates to:
  /// **'Toggle Selection Panel'**
  String get toggleSelectionPanel;

  /// Button label to clear the app's cache
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCache;

  /// Message shown when the cache is completely cleared
  ///
  /// In en, this message translates to:
  /// **'Complete cache cleared'**
  String get cacheCompletelyCleared;

  /// Message shown when there is no cache to clear
  ///
  /// In en, this message translates to:
  /// **'No cache found to clear'**
  String get noCacheCleared;

  /// Message shown when cache is cleared for a specific store
  ///
  /// In en, this message translates to:
  /// **'Cache cleared for {storeName}'**
  String cacheClearedFor(String storeName);

  /// Message in visualization setting
  ///
  /// In en, this message translates to:
  /// **'Show fields as'**
  String get showFieldsAs;

  /// Message in visualization setting
  ///
  /// In en, this message translates to:
  /// **'Rows filter as'**
  String get rowsFilterAs;

  /// Option to show rows as a single combobox
  ///
  /// In en, this message translates to:
  /// **'Single combobox (select only one row at a time)'**
  String get singleRowFilter;

  /// Option to show rows as a multi combobox
  ///
  /// In en, this message translates to:
  /// **'Multi combobox (select multiple rows at a time)'**
  String get multiRowFilter;

  /// Button label to take a picture using the device camera
  ///
  /// In en, this message translates to:
  /// **'Take picture'**
  String get takePicture;

  /// Message shown when trying to take a picture from a desktop device
  ///
  /// In en, this message translates to:
  /// **'It is not possible to take image from desktop'**
  String get itIsNotPossibleTakeImageFromDesktop;

  /// Button label to take a picture of the field using the device camera
  ///
  /// In en, this message translates to:
  /// **'Take field picture'**
  String get takeFieldPicture;

  /// Button label to take a picture of the plant using the device camera
  ///
  /// In en, this message translates to:
  /// **'Take plant picture'**
  String get takePlantPicture;

  /// Link text to reset the password
  ///
  /// In en, this message translates to:
  /// **'Forgotten your password? Reset it'**
  String get resetPassword;

  /// Text showing the number of selected plants
  ///
  /// In en, this message translates to:
  /// **'Selected plant number: {count}'**
  String selectedPlantNumber(int count);

  /// Select rows in map
  ///
  /// In en, this message translates to:
  /// **'Select rows'**
  String get selectRows;

  /// All rows selected
  ///
  /// In en, this message translates to:
  /// **'All rows'**
  String get allRows;

  /// Selected only a row
  ///
  /// In en, this message translates to:
  /// **'Row {value}'**
  String selectedRow(String value);

  /// Title for version mismatch dialog
  ///
  /// In en, this message translates to:
  /// **'Server and app version mismatch'**
  String get versionMismatch;

  /// Warning message for major version mismatch between server and app
  ///
  /// In en, this message translates to:
  /// **'The server version ({serverVersion}) and the app version ({appVersion}) have a major version difference. Some features may not work properly. Please consider updating the app or contacting the server administrator.'**
  String majorVersionMismatchWarning(String serverVersion, String appVersion);

  /// Warning message for minor version mismatch between server and app
  ///
  /// In en, this message translates to:
  /// **'The server version ({serverVersion}) and the app version ({appVersion}) have a minor version difference. Most features should work properly, but some issues may arise. Please consider updating the app or contacting the server administrator.'**
  String minorVersionMismatchWarning(String serverVersion, String appVersion);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'it', 'ja', 'sv'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
