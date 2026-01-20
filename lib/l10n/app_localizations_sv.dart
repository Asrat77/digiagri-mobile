// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get setOperations => 'Ställ in operationer';

  @override
  String get addNew => 'Lägg till ny';

  @override
  String get uploadNewImage => 'Skicka upp ny bild';

  @override
  String get address => 'Adress';

  @override
  String get website => 'Webbsida';

  @override
  String get email => 'E-post';

  @override
  String get welcome => 'Välkommen';

  @override
  String get checkingLocationPermission => 'Kontrollerar platsrättigheter';

  @override
  String get locationPermissionHandled => 'Platsrättigheter hanterade';

  @override
  String get loadingPreferences => 'Läser in inställningar';

  @override
  String get preferencesLoaded => 'Inställningar inlästa';

  @override
  String get errorWhileGettingLocationPermission =>
      'Fel vid hämtning av platsrättigheter';

  @override
  String get errorWhileReadingPreferences => 'Fel vid läsning av inställningar';

  @override
  String get errorWhileEnablingGps => 'Fel vid aktivering av GPS';

  @override
  String get pleaseLoginToTheServerInTheSettingsPageToUseTheApp =>
      'Logga in på servern på inställningssidan för att använda appen.';

  @override
  String get goToLogInSettingsPage => 'Gå till inloggning på inställningssidan';

  @override
  String get registerNewUser => 'Registrera en ny användare';

  @override
  String get enablingGps => 'Aktiverar GPS';

  @override
  String get gpsEnabled => 'GPS aktiverad';

  @override
  String get loadingData => 'Läser in data...';

  @override
  String get unableToConnectToTheServer => 'Kunde inte ansluta till servern';

  @override
  String get clickOnTheLeafIconToSelectPlants =>
      'Klicka på lövikonen för att välja grödor';

  @override
  String get addMultipleObservations => 'Lägg till flera observationer';

  @override
  String get addObservationToPlants =>
      'Lägg till observation till valda grödor';

  @override
  String get addMultipleOperations => 'Lägg till flera operationer';

  @override
  String get addOperationToPlants => 'Lägg till operation till valda grödor';

  @override
  String get noDataFound => 'Inget data hittades';

  @override
  String get loadingMapData => 'Läser in kartdata...';

  @override
  String get savingData => 'Sparar data...';

  @override
  String errorLoadingFieldPlantPoleData(String error) {
    return 'Fel vid datainläsning av fält/gröda/stolpe: $error';
  }

  @override
  String errorBuildingMapView(String error) {
    return 'Fel när kartvyn byggdes: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Fel vid inläsning av data: $error';
  }

  @override
  String observerUserNotFound(String username) {
    return 'Åskådaranvändare hittades inte: $username';
  }

  @override
  String get addingObservation => 'Lägger till observation...';

  @override
  String get plantUploadError => 'Fel vid uppladdning av gröda';

  @override
  String get rowUploadError => 'Fel vid uppladdning av rad';

  @override
  String get machineryUploadError => 'Fel vid uppladdning av maskin';

  @override
  String get operationUploadError => 'Fel vid uppladdning av operation';

  @override
  String get treatmentUploadError => 'Fel vid uppladdning av behandling';

  @override
  String get irrigationUploadError => 'Fel vid uppladdning av bevattning';

  @override
  String get materialUploadError => 'Fel vid uppladdning av material';

  @override
  String get fieldUploadError => 'Fel vid uppladdning av fält';

  @override
  String get subfieldUploadError => 'Fel vid uppladdning av delfält';

  @override
  String get observationUploadError => 'Fel vid uppladdning av observation';

  @override
  String get measureUploadError => 'Fel vid uppladdning av mått';

  @override
  String get unableToRetrieveRowOfId => 'Kunde inte hämta rad för id';

  @override
  String get unableToRetrievePlantOfId => 'Kunde inte hämta gröda för id';

  @override
  String get unableToRetrieveMachineryOfId => 'Kunde inte hämta maskin för id';

  @override
  String get unableToRetrieveOperationOfId =>
      'Kunde inte hämta operation för id';

  @override
  String get unableToRetrieveTreatmentOfId =>
      'Kunde inte hämta behandling för id';

  @override
  String get unableToRetrieveMaterialOfId => 'Kunde inte hämta material för id';

  @override
  String get unableToRetrieveIrrigationOfId =>
      'Kunde inte hämta bevattning för id';

  @override
  String get unableToRetrieveFieldOfId => 'Kunde inte hämta fält för id';

  @override
  String get unableToRetrieveSubfieldOfId => 'Kunde inte hämta delfält för id';

  @override
  String get unableToRetrieveEvidenceOfId =>
      'Kunde inte hämta experiment för id';

  @override
  String get unableToRetrieveObservationOfId =>
      'Kunde inte hämta observation för id';

  @override
  String get unableToRetrieveMeasureOfId => 'Kunde inte hämta mått för id';

  @override
  String get clickOnTheLeafIconToReportDeadPlants =>
      'Klicka på lövikonen för att byta material eller tilldela död';

  @override
  String get reportPlantDeaths => 'Byt material eller tilldela död till grödor';

  @override
  String get plantsSuccessfullyDeleted => 'Grödorna togs bort';

  @override
  String get addMultipleMeasurements => 'Lägg till flera mått';

  @override
  String get chooseYourBackgroundMaps => 'Välj dina bakgrundskartor';

  @override
  String get addCustomMap => 'Lägg till anpassad karta';

  @override
  String get name => 'Namn';

  @override
  String get url => 'URL';

  @override
  String get subdomains => 'Underdomäner';

  @override
  String get subdomainsHelper => 'Ange underdomänerna separerade med komma';

  @override
  String get layers => 'Lager';

  @override
  String get layersHelper => 'Ange lagren separerade med komma';

  @override
  String get format => 'Format';

  @override
  String get version => 'Version';

  @override
  String get addMeasurementsToPlant => 'Lägg till mått till gröda';

  @override
  String get settings => 'Inställningar';

  @override
  String get about => 'Om';

  @override
  String get aboutDigAgriApp => 'Om DigiAgriApp';

  @override
  String get aboutDescr1 =>
      '**DigiAgriApp** är en plattformsoberoende applikation, främst avsedd för mobila enheter, för hantering av all information relaterad till jordbruksmark.';

  @override
  String get aboutDescr2 =>
      'Den är *mycket mångsidig* och kan användas i allt från *små familjeträdgårdar* till *stora kommersiella odlingar* och *komplexa försöksfält*.';

  @override
  String get aboutDescr3 =>
      '**DigiAgriApp** är baserad på robusta och väl etablerade öppen källkodsprojekt.';

  @override
  String get anErrorOccurred => 'Ett fel inträffade';

  @override
  String get ok => 'Ok';

  @override
  String get slogan =>
      '## FOSS-applikationen för övervakning av dina jordbruksmarker';

  @override
  String get applicationVersion => 'Applikationsversion';

  @override
  String get license => 'Licens';

  @override
  String get fullLicense =>
      '**DigiAgriApp** är tillgänglig under **General Public License, version 3**.';

  @override
  String get supporter => 'Supporter';

  @override
  String get fullSupporter => '**DigiAgriApp** har utvecklats med stöd av';

  @override
  String get sourceCode => 'Källkod';

  @override
  String get fullSourceCode =>
      'Du hittar källkoden i **DigiAgriApp GitLab-projektet**';

  @override
  String get chooseTheChartToShow => 'Välj diagrammet att visa';

  @override
  String get serverSettings => 'Serverinställningar';

  @override
  String get serverConfigurationAndLogIn => 'Serverkonfiguration och logga in';

  @override
  String get visualizationSettings => 'Visualiseringsinställningar';

  @override
  String get appVisualizationSettings => 'Inställningar för appvisualisering';

  @override
  String get digiAgriAppServerLogin => 'Logga in på DigiAgriApp-server';

  @override
  String get serverUrl => 'Serverns URL';

  @override
  String get serverUrlError =>
      'Serveradressen måste börja med HTTP eller HTTPS';

  @override
  String get serverUrlIsRequired => 'Serverns URL krävs';

  @override
  String get enterValidUrl => 'Ange en giltig URL';

  @override
  String get username => 'Användarnamn';

  @override
  String get usernameIsRequired => 'Användarnamn krävs';

  @override
  String get emailIsRequired => 'E-post krävs';

  @override
  String get serverUsername => 'Användarnamn på servern';

  @override
  String get enterValidUsername => 'Ange ett giltigt användarnamn';

  @override
  String get password => 'Lösenord';

  @override
  String get passwordIsRequired => 'Lösenord krävs';

  @override
  String get enterValidPassword => 'Ange ett giltigt lösenord';

  @override
  String get serverPassword => 'Serverlösenord';

  @override
  String get verifyPassword => 'Verifiera lösenord';

  @override
  String get pleaseVerifyYourPassword => 'Verifiera ditt lösenord';

  @override
  String get passwordsDoNotMatch => 'Lösenorden stämmer inte överens';

  @override
  String get logIn => 'Logga in';

  @override
  String get notConnectedLogIn => 'Du är inte ansluten. Logga in först';

  @override
  String get lastValidConnectionAt => 'Senaste giltiga anslutning den';

  @override
  String get chooseVisualizationDays =>
      'Välj antalet dagar för datavisualisering';

  @override
  String get enterDaysNumber => 'Ange antal dagar';

  @override
  String get showPlantsInTheFieldMap => 'Visa grödor i fältkartan';

  @override
  String get showPlantsInTheSubfieldMap => 'Visa grödor i delfältskartan';

  @override
  String get showRowsInTheFieldMap => 'Visa rad i fältkartan';

  @override
  String get showPlantsSubtitle =>
      'Markera visar alla grödor på fältkartan, detta kan ta längre tid om det finns flera tusen grödor';

  @override
  String get showRowsSubtitle => 'Markerade visar alla rader i fältkartan';

  @override
  String get showPlantsSubfieldSubtitle =>
      'Markerade visar alla grödor i delfältkartan, detta kan ta längre tid om det finns flera tusen grödor';

  @override
  String get showAllCharts => 'Visa alla diagram';

  @override
  String get showAllChartsSubtitle =>
      'Markerat visar alla möjliga diagram, omarkerat visar endast ett diagram åt gången som kan väljas i rullgardinsmenyn';

  @override
  String get expandAllCollapsiblePanels => 'Expandera alla hopfällbara paneler';

  @override
  String get chooseTypeOfBandData => 'Välj typ av banddata';

  @override
  String get chooseTypeOfSensor => 'Välj sensortyp för din kamera';

  @override
  String get noDataAvailable => 'Inget data tillgängligt';

  @override
  String get statistics => 'Statistik';

  @override
  String get unableToLoadViewFor => 'Kunde inte läsa in vy för';

  @override
  String get unabletoLoadData => 'Kunde inte läsa in data';

  @override
  String get language => 'Språk';

  @override
  String get clickOnAFieldToOpenIt =>
      'Klicka på ett fält för att visa detaljer';

  @override
  String get clickOnASubfieldToOpenIt =>
      'Klicka på ett delfält för att visa detaljer';

  @override
  String get assignLabelPlant => 'Tilldela etikett till gröda';

  @override
  String get addMultipleLabels => 'Lägg till flera etiketter';

  @override
  String get info => 'Info';

  @override
  String get mapView => 'Kartvy';

  @override
  String get farmName => 'Gårdsnamn';

  @override
  String get fieldName => 'Fältnamn';

  @override
  String get subfieldName => 'Delfältsnamn';

  @override
  String get rowName => 'Radnamn';

  @override
  String get plantName => 'Grödnamn';

  @override
  String get plantLabel => 'Grödetikett';

  @override
  String get soil => 'Jord';

  @override
  String get management => 'Hantering';

  @override
  String get area => 'Yta (m²)';

  @override
  String get length => 'Längd (m)';

  @override
  String get position => 'Position';

  @override
  String get lat => 'Latitud';

  @override
  String get lon => 'Longitud';

  @override
  String get activeMaterials => 'Aktiva material';

  @override
  String get activeMaterial => 'Aktivt material';

  @override
  String get note => 'Anteckning';

  @override
  String get editField => 'Redigera fält';

  @override
  String get editSubfield => 'Redigera delfält';

  @override
  String get editRow => 'Redigera rad';

  @override
  String get editPlant => 'Redigera gröda';

  @override
  String get editExperiment => 'Redigera experiment';

  @override
  String get itIsNotYetPossibleToUploadImagesFromDesktop =>
      'Det är ännu inte möjligt att skicka upp bilder från skrivbordet';

  @override
  String get aSensorForThisDeviceCouldNotBeCreatedOnTheServer =>
      'En sensor för denna enhet kunde inte skapas på servern.';

  @override
  String get pleaseSetTheBandBata => 'Ställ in banddata';

  @override
  String get couldNotUploadPictureToServer =>
      'Kunde inte skicka upp bild till servern.';

  @override
  String get couldNotTakePictureFromGallery =>
      'Kunde inte ta bild från galleriet';

  @override
  String get noDatafunctionAvailableForType =>
      'Ingen DataFunction tillgänglig för typ:';

  @override
  String get from => 'från';

  @override
  String get to => 'till';

  @override
  String get row => 'Rad';

  @override
  String get sampling => 'Prov';

  @override
  String get images => 'Bilder';

  @override
  String get machineries => 'Maskiner';

  @override
  String get charts => 'Diagram';

  @override
  String get rows => 'Rader';

  @override
  String get materials => 'Material';

  @override
  String get irrigations => 'Bevattningar';

  @override
  String get irrigation => 'Bevattning';

  @override
  String get plants => 'Grödor';

  @override
  String get plant => 'Gröda';

  @override
  String get subfields => 'Delfält';

  @override
  String get operations => 'Operationer';

  @override
  String get treatments => 'Behandlingar';

  @override
  String get experiments => 'Experiment';

  @override
  String get observations => 'Observationer';

  @override
  String get thesis => 'Tes';

  @override
  String get thesisPlant => 'Etikett för gröda';

  @override
  String get measures => 'Mått';

  @override
  String get fieldsList => 'Fältlista';

  @override
  String get machines => 'Maskiner';

  @override
  String get map => 'Karta';

  @override
  String get list => 'Lista';

  @override
  String get deadPlant => 'Död gröda';

  @override
  String get noMaterial => 'Inget material';

  @override
  String get experiment => 'Experiment';

  @override
  String get operation => 'Operation';

  @override
  String get observation => 'Observation';

  @override
  String get treatment => 'Behandling';

  @override
  String get material => 'Material';

  @override
  String get measure => 'Mått';

  @override
  String get subfield => 'Delfält';

  @override
  String get field => 'Fält';

  @override
  String get image => 'Bild';

  @override
  String get machinery => 'Maskin';

  @override
  String get detectInsect => 'Upptäck insekter på klisterfälla';

  @override
  String get noCameraFound => 'Ingen kamera hittades';

  @override
  String get noImageTaken => 'Ingen bild togs';

  @override
  String get noMessageAvailable => 'Inget meddelande tillgängligt';

  @override
  String get unknownError => 'Okänt fel';

  @override
  String get detectInsectImageUpload => 'Skicka upp bild på upptäckt insekt';

  @override
  String get uploadingImage => 'Skickar upp bild...';

  @override
  String get imageUploadedNoResponse =>
      'Bild uppskickad men inget svar från servern.';

  @override
  String get unableLoadImageId => 'Kunde inte skicka upp bild med id:';

  @override
  String get save => 'Spara';

  @override
  String get enterEditMode => 'Gå in i redigeringsläge';

  @override
  String get stillEditingGeometry => 'Du redigerar fortfarande en geometri.';

  @override
  String get pleaseFinishEditingBeforeSaving =>
      'Avsluta redigeringen innan du sparar.';

  @override
  String get unableGetToken => 'Kunde inte få token.';

  @override
  String get pleaseFillNecessaryParametersLogin =>
      'Fyll i nödvändiga uppgifter för att logga in.';

  @override
  String get cameraSettings => 'Kamerainställningar';

  @override
  String get configureCameraSettings => 'Konfigurera kamerainställningar';

  @override
  String get addDeviceSensor => 'LÄGG TILL ENHET SOM SENSOR';

  @override
  String get doYouWantLoadImages =>
      'Vill du använda din enhet för att läsa in bilder? I så fall kommer din enhet att konfigureras som en sensor.';

  @override
  String get camera => 'Kamera';

  @override
  String get resolution => 'Upplösning';

  @override
  String get cameraResolution => 'Kamerans upplösning';

  @override
  String get frame => 'Bildruta';

  @override
  String get width => 'Bredd';

  @override
  String get height => 'Höjd';

  @override
  String get widthNeedsToBeInteger => 'Bredden måste vara ett heltal';

  @override
  String get heightNeedsToBeInteger => 'Höjden måste vara ett heltal';

  @override
  String get color => 'Färg';

  @override
  String get createAccount => 'Skapa konto';

  @override
  String get accountCreationRequestSentCheckYourEmail =>
      'Begäran om att skapa konto har skickats, kontrollera din e-post för ytterligare instruktioner.';

  @override
  String get couldNotLoadSubfieldGeometry =>
      'Det gick inte att läsa in delfältets geometri.';

  @override
  String get showFarmInfo => 'Visa gårdsinfo';

  @override
  String get noFormAvailable => 'Inget formulär tillgängligt för namnet ';

  @override
  String get showAllInformation =>
      'Visa all information relaterat till element.';

  @override
  String get showAllInformationAlsoDuplicated =>
      'Markerade visar all information relaterad till element, även de som redan är duplicerade (som gård eller fält för en gröda).';

  @override
  String get allowMapRotation => 'Tillåt kartrotation (experimentellt)';

  @override
  String get imageSuccessfullyUploaded => 'Bilden har skickats upp.';

  @override
  String get savedSuccessfully => 'Data sparades.';

  @override
  String get couldNotGetCurrentLocation =>
      'Det gick inte att hämta aktuell plats.';

  @override
  String get locationServicesDisabled =>
      'Platsbaserade tjänster är inaktiverade.';

  @override
  String get locationPermissionsDenied => 'Behörighet för plats nekades.';

  @override
  String get locationPermissionsPermanentlyDenied =>
      'Behörighet för plats nekas permanent.';

  @override
  String get goHome => 'Gå till gårdslistan';

  @override
  String get goBack => 'Gå till föregående sida';

  @override
  String get navigationAllPlants => 'Alla grödor';

  @override
  String get navigationNamedPlants => 'Namngivna grödor';

  @override
  String get legend => 'Förklarning';

  @override
  String get colorBy => 'Färglägg efter';

  @override
  String get labelClassic => 'Klassisk';

  @override
  String get labelMaterials => 'Material';

  @override
  String get loadingMap => 'Läser in karta...';

  @override
  String get errorBuildingView => 'Fel när vyn byggdes';

  @override
  String get assignMaterialTo => 'Tilldela material till';

  @override
  String get remove => 'Ta bort';

  @override
  String get selectAPlantOnTheMapToAssignMaterial =>
      'Välj en gröda på kartan för att tilldela material';

  @override
  String get assignMaterialToAllSelected => 'Tilldela material till alla valda';

  @override
  String get materialsSuccessfullyAssigned => 'Material tilldelade.';

  @override
  String get loadingMaterials => 'Läser in material...';

  @override
  String get errorLoadingMaterials => 'Fel vid inläsning av material';

  @override
  String get plantsSelectedLowercase => 'grödor valda';

  @override
  String get reviewPendingAssignmentsBelowOrSelectMorePlantsOnMap =>
      'Granska väntande tilldelningar nedan eller välj fler grödor på kartan.';

  @override
  String get selectPlantsOnMapToAssignMaterial =>
      'Välj grödor på kartan för att tilldela material';

  @override
  String get pleaseSelectPlantsOnTheMapFirst => 'Välj först grödor på kartan.';

  @override
  String assignMaterialToNSelectedPlants(Object count) {
    return 'Tilldela material till $count valda grödor.';
  }

  @override
  String get pendingAssignments => 'Väntande tilldelningar';

  @override
  String get removeAssignment => 'Ta bort tilldelning';

  @override
  String get saveMaterialAssignments => 'Spara materialtilldelningar';

  @override
  String get materialAssignmentsSavedSuccessfully =>
      'Materialtilldelningar sparades.';

  @override
  String get errorSavingSomeMaterialAssignments =>
      'Fel vid sparning av några materialtilldelningar.';

  @override
  String get chooseAMaterial => 'Välj ett material';

  @override
  String get errorProcessingSomeAssignments =>
      'Fel vid behandling av några tilldelningar.';

  @override
  String get plantsReportedDeadAndMaterialsAssignedSuccessfully =>
      'Grödor rapporterades som döda och material tilldelades.';

  @override
  String get reportDeathsAndAssignMaterials =>
      'Rapportera döda och tilldela material';

  @override
  String get assignLabelFromFile => 'Tilldela etiketter från fil';

  @override
  String get uploadCSV => 'Skicka upp CSV-fil';

  @override
  String get processLabels => 'Behandla etiketter';

  @override
  String get fileSelectedPrefix => 'Fil:';

  @override
  String get rowsFoundInCSV => 'rader hittades.';

  @override
  String get noFileSelectedPrompt => 'Välj en CSV-fil för att börja.';

  @override
  String get parsingCSV => 'Tolkar CSV...';

  @override
  String get processingLabelsMessage => 'Behandlar etiketter...';

  @override
  String get labelsAssignedSuccessfullyFromFile =>
      'Etiketter tilldelades från filen.';

  @override
  String get errorAssigningLabelsFromFile =>
      'Fel vid tilldelning av etiketter från fil.';

  @override
  String get errorParsingCSVFile => 'Fel vid tolkning av CSV-filen.';

  @override
  String get invalidCSVFormat =>
      'Ogiltigt CSV-format. Förväntade kolumner: label, thesis, experiment.';

  @override
  String get noDataToProcess => 'Inget data att behandla.';

  @override
  String get selectAPlantFirst => 'Välj en gröda först.';

  @override
  String get farmNotSelected => 'Gård inte vald.';

  @override
  String get errorFetchingExperimentsList =>
      'Kunde inte hämta experimentlistan.';

  @override
  String experimentNotFound(String experimentName) {
    return 'Experimentet hittades inte: $experimentName';
  }

  @override
  String get thesisPlantsForPrefix => 'Tesgrödor för';

  @override
  String get assignmentRemoved => 'Tilldelning togs bort.';

  @override
  String get copyMaterial => 'Kopiera material';

  @override
  String get noPlantsFound => 'Inga växter hittades.';

  @override
  String get pleaseSelectAFieldFirst => 'Vänligen välj ett fält först.';

  @override
  String get confirmCopy => 'Bekräfta kopiering';

  @override
  String confirmCopyMaterial(Object fromPlant, Object toPlant) {
    return 'Är du säker på att du vill kopiera materialet från växt $fromPlant till växt $toPlant?';
  }

  @override
  String confirmCopyMaterialById(Object fromPlant, Object toPlant) {
    return 'Är du säker på att du vill kopiera materialet från växt med ID $fromPlant till växt med ID $toPlant?';
  }

  @override
  String get cancel => 'Avbryt';

  @override
  String get confirm => 'Bekräfta';

  @override
  String get noActiveMaterialsToCopy =>
      'Den valda växten har inga aktiva material att kopiera.';

  @override
  String errorRetrievingMaterials(Object error) {
    return 'Fel vid hämtning av material: $error';
  }

  @override
  String materialNotFound(Object materialName) {
    return 'Kunde inte hitta material med namn: $materialName';
  }

  @override
  String errorCopyingMaterial(Object error) {
    return 'Fel vid kopiering av material: $error';
  }

  @override
  String get materialCopiedSuccessfully => 'Material kopierat framgångsrikt';

  @override
  String get moveLabels => 'Flytta etiketter';

  @override
  String get moveLabelDialogTitle => 'Flytta etikett';

  @override
  String moveLabelConfirmationMessage(String label, String sourcePlantId,
      String targetPlantId, Object sourceLabel, Object targetLabel) {
    return 'Vill du flytta etiketten från \"$sourceLabel\" till \"$targetLabel\"?';
  }

  @override
  String labelMoveConfirmed(String sourceLabel, String targetLabel) {
    return 'Etikett flyttad från \"$sourceLabel\" till \"$targetLabel\" bekräftad';
  }

  @override
  String processingLabelsForPlants(int plantCount) {
    return 'Bearbetar etiketter för $plantCount växter...';
  }

  @override
  String get addAndEditLabel => 'Lägg till och redigera etikett';

  @override
  String get addLabel => 'Lägg till etikett';

  @override
  String get toggleSelectionPanel => 'Växla markeringspanel';

  @override
  String get clearCache => 'Rensa cache';

  @override
  String get cacheCompletelyCleared => 'Cache rensad helt.';

  @override
  String get noCacheCleared => 'Ingen cache rensad.';

  @override
  String cacheClearedFor(String storeName) {
    return 'Cache tömd för $storeName';
  }

  @override
  String get showFieldsAs => 'Visa fält som';

  @override
  String get rowsFilterAs => 'Rader filtreras som';

  @override
  String get singleRowFilter =>
      'Enkel kombinationsruta (välj endast en rad åt gången)';

  @override
  String get multiRowFilter =>
      'Multipel kombinationsruta (välj flera rader samtidigt)';

  @override
  String get takePicture => 'Ta bild';

  @override
  String get itIsNotPossibleTakeImageFromDesktop =>
      'Det är inte möjligt att ta bild från skrivbordet';

  @override
  String get takeFieldPicture => 'Ta fältbild';

  @override
  String get takePlantPicture => 'Ta grödbild';

  @override
  String get resetPassword => 'Glömt ditt lösenord? Återställ det';

  @override
  String selectedPlantNumber(int count) {
    return 'Valde gröda nummer: $count';
  }

  @override
  String get selectRows => 'Välj rader';

  @override
  String get allRows => 'Alla rader';

  @override
  String selectedRow(String value) {
    return 'Rad $value';
  }

  @override
  String get versionMismatch => 'Server and app version mismatch';

  @override
  String majorVersionMismatchWarning(String serverVersion, String appVersion) {
    return 'The server version ($serverVersion) and the app version ($appVersion) have a major version difference. Some features may not work properly. Please consider updating the app or contacting the server administrator.';
  }

  @override
  String minorVersionMismatchWarning(String serverVersion, String appVersion) {
    return 'The server version ($serverVersion) and the app version ($appVersion) have a minor version difference. Most features should work properly, but some issues may arise. Please consider updating the app or contacting the server administrator.';
  }
}
