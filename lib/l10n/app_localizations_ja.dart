// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get setOperations => '操作設定';

  @override
  String get addNew => '新規追加';

  @override
  String get uploadNewImage => 'Upload new image';

  @override
  String get address => '宛先';

  @override
  String get website => 'ウェブサイト';

  @override
  String get email => 'Eメール';

  @override
  String get welcome => 'ようこそ';

  @override
  String get checkingLocationPermission => '位置情報の許可を確認する';

  @override
  String get locationPermissionHandled => '位置情報の許可の処理';

  @override
  String get loadingPreferences => '設定を読み込んでいます';

  @override
  String get preferencesLoaded => '環境設定の読込完了';

  @override
  String get errorWhileGettingLocationPermission => '位置情報の許可を取得中にエラーが発生しました';

  @override
  String get errorWhileReadingPreferences => '環境設定の読み取り中にエラーが発生しました';

  @override
  String get errorWhileEnablingGps => 'GPS を有効にする際にエラーが発生しました';

  @override
  String get pleaseLoginToTheServerInTheSettingsPageToUseTheApp =>
      'アプリを使用するには、設定ページでサーバーにログインしてください。';

  @override
  String get goToLogInSettingsPage => 'ログイン設定ページに移動する';

  @override
  String get registerNewUser => '新規ユーザーを登録する';

  @override
  String get enablingGps => 'GPSを有効にする';

  @override
  String get gpsEnabled => 'GPSが有効';

  @override
  String get loadingData => 'データをロード中';

  @override
  String get unableToConnectToTheServer => 'サーバーに接続できません';

  @override
  String get clickOnTheLeafIconToSelectPlants =>
      '植物を選択するには、葉っぱのアイコンをクリックしてください';

  @override
  String get addMultipleObservations => '複数の観察を追加する';

  @override
  String get addObservationToPlants => '植物に観察を加える';

  @override
  String get addMultipleOperations => 'Add Multiple Operations';

  @override
  String get addOperationToPlants => 'Add Operation to Selected Plants';

  @override
  String get noDataFound => 'データが見つかりません';

  @override
  String get loadingMapData => '地図データを読み込み中...';

  @override
  String get savingData => 'データを保存中...';

  @override
  String errorLoadingFieldPlantPoleData(String error) {
    return '圃場/植物/支柱データの読み込みエラー: $error';
  }

  @override
  String errorBuildingMapView(String error) {
    return '地図ビューの構築エラー: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'データ読み込みエラー: $error';
  }

  @override
  String observerUserNotFound(String username) {
    return '観測者ユーザーが見つかりません: $username';
  }

  @override
  String get addingObservation => '観察を追加中...';

  @override
  String get plantUploadError => '作物アップロードエラー';

  @override
  String get rowUploadError => '列アップロードエラー';

  @override
  String get machineryUploadError => '機械アップロードエラー';

  @override
  String get operationUploadError => 'アップロード操作エラー';

  @override
  String get treatmentUploadError => '治療アップロードエラー';

  @override
  String get irrigationUploadError => '灌漑アップロードエラー';

  @override
  String get materialUploadError => '資料アップロードエラー';

  @override
  String get fieldUploadError => '圃場アップロードエラー';

  @override
  String get subfieldUploadError => '副圃場アップロードエラー';

  @override
  String get observationUploadError => '観測アップロードエラー';

  @override
  String get measureUploadError => '測定のアップロードエラー';

  @override
  String get unableToRetrieveRowOfId => 'ID の行を取得できません';

  @override
  String get unableToRetrievePlantOfId => 'IDのプラントを取得できません';

  @override
  String get unableToRetrieveMachineryOfId => '機械のIDを取得できません';

  @override
  String get unableToRetrieveOperationOfId => 'ID の操作を取得できません';

  @override
  String get unableToRetrieveTreatmentOfId => 'IDの処理を取得できません';

  @override
  String get unableToRetrieveMaterialOfId => 'IDの資料を取得できません';

  @override
  String get unableToRetrieveIrrigationOfId => 'IDの灌漑を取得できません';

  @override
  String get unableToRetrieveFieldOfId => 'ID フィールドを取得できません';

  @override
  String get unableToRetrieveSubfieldOfId => '副圃場のIDが取得できません';

  @override
  String get unableToRetrieveEvidenceOfId => 'IDをもつ試験の情報を取得できません';

  @override
  String get unableToRetrieveObservationOfId => '特定のIDを持つ観察の情報を取得できません';

  @override
  String get unableToRetrieveMeasureOfId => 'IDの測定値を取得できません';

  @override
  String get clickOnTheLeafIconToReportDeadPlants =>
      '枯れた植物を報告するには、葉っぱのアイコンをクリックしてください';

  @override
  String get reportPlantDeaths => '作物の枯死の報告';

  @override
  String get plantsSuccessfullyDeleted => '作物はうまく取り除かれました';

  @override
  String get addMultipleMeasurements => '複数の測定結果を加える';

  @override
  String get chooseYourBackgroundMaps => '背景の地図を選択してください';

  @override
  String get addCustomMap => 'カスタム地図を追加する';

  @override
  String get name => '名前';

  @override
  String get url => 'URL';

  @override
  String get subdomains => 'サブドメイン';

  @override
  String get subdomainsHelper => 'カンマで区切ってサブドメインを入力してください';

  @override
  String get layers => 'GISレイヤー';

  @override
  String get layersHelper => 'レイヤーをカンマで区切って入力してください';

  @override
  String get format => '体裁';

  @override
  String get version => 'バージョン';

  @override
  String get addMeasurementsToPlant => '測定値を植物に追加する';

  @override
  String get settings => '設定';

  @override
  String get about => 'について';

  @override
  String get aboutDigAgriApp => 'DigiAgriAppについて';

  @override
  String get aboutDescr1 =>
      '「DigiAgriApp」は、農業分野に関連する全ての情報を管理するために設計された、主にモバイル向けのマルチプラットフォームアプリケーションです。';

  @override
  String get aboutDescr2 => '非常に汎用性が高く、小規模な家庭菜園から大規模な栽培区画、複雑な実験圃場まで幅広く使用できます。';

  @override
  String get aboutDescr3 => '「DigiAgriApp」は、堅牢で確立されたオープンソースプロジェクトに基づいています';

  @override
  String get anErrorOccurred => 'エラーが発生しました';

  @override
  String get ok => 'わかりました';

  @override
  String get slogan => 'あなたの圃場を観察するためのFOSSアプリケーション';

  @override
  String get applicationVersion => 'アプリケーションのバージョン';

  @override
  String get license => '許可';

  @override
  String get fullLicense =>
      '「DigiAgriApp」は、「General Public License, version 3」の下で利用可能です。';

  @override
  String get supporter => '味方';

  @override
  String get fullSupporter => '**DigiAgriApp**は、以下のサポートを受けて開発されています';

  @override
  String get sourceCode => 'ソースコード';

  @override
  String get fullSourceCode => 'ソースコードは**DigiAgriApp GitLabプロジェクト**で見つかります';

  @override
  String get chooseTheChartToShow => '表示するチャートを選択してください';

  @override
  String get serverSettings => 'サーバー設定';

  @override
  String get serverConfigurationAndLogIn => 'サーバーの設定とログイン';

  @override
  String get visualizationSettings => '視覚化設定';

  @override
  String get appVisualizationSettings => 'アプリの視覚化設定';

  @override
  String get digiAgriAppServerLogin => 'DigiAgriApp サーバーログイン';

  @override
  String get serverUrl => 'サーバーURL';

  @override
  String get serverUrlError => 'サーバーURLはHTTPまたはHTTPSで始まる必要があります';

  @override
  String get serverUrlIsRequired => 'サーバーURLは必須です';

  @override
  String get enterValidUrl => '有効なURLを入力してください';

  @override
  String get username => 'ユーザー名';

  @override
  String get usernameIsRequired => 'ユーザー名は必須です';

  @override
  String get emailIsRequired => 'メールアドレスは必須です';

  @override
  String get serverUsername => 'サーバーユーザー名';

  @override
  String get enterValidUsername => '有効なユーザー名を入力してください';

  @override
  String get password => 'パスワード';

  @override
  String get passwordIsRequired => 'パスワードは必須です';

  @override
  String get enterValidPassword => '有効なパスワードを入力して下さい';

  @override
  String get serverPassword => 'サーバーパスワード';

  @override
  String get verifyPassword => 'パスワードを確認';

  @override
  String get pleaseVerifyYourPassword => 'パスワードを確認してください';

  @override
  String get passwordsDoNotMatch => 'パスワードが一致しません';

  @override
  String get logIn => 'ログイン';

  @override
  String get notConnectedLogIn => '接続されていません。ログインしてください';

  @override
  String get lastValidConnectionAt => '最後の有効な接続';

  @override
  String get chooseVisualizationDays => 'データの可視化日数を選択する';

  @override
  String get enterDaysNumber => '日数を入力してください';

  @override
  String get showPlantsInTheFieldMap => '圃場マップに植物を表示する';

  @override
  String get showPlantsInTheSubfieldMap => '副圃場マップに植物を表示する';

  @override
  String get showRowsInTheFieldMap => '圃場マップに列を表示';

  @override
  String get showPlantsSubtitle =>
      '圃場マップ内のすべての植物を表示するようにチェックします。植物が数千ある場合は、さらに時間がかかる可能性があります。';

  @override
  String get showRowsSubtitle => '圃場マップのすべての列を表示するようにチェックしました';

  @override
  String get showPlantsSubfieldSubtitle =>
      'チェックすると副圃場マップ内のすべての植物が表示されます。植物が数千ある場合は時間がかかる可能性があります。';

  @override
  String get showAllCharts => 'すべてのチャートを表示';

  @override
  String get showAllChartsSubtitle =>
      'チェックするとすべてのチャートが表示され、チェックを外すとドロップダウンで選択できるチャートが 1 つだけ表示されます。';

  @override
  String get expandAllCollapsiblePanels => 'すべての折りたたみ可能なパネルを展開する';

  @override
  String get chooseTypeOfBandData => 'バンドデータのタイプを選択する';

  @override
  String get chooseTypeOfSensor => 'カメラのセンサーの種類を選択してください';

  @override
  String get noDataAvailable => '利用可能なデータがありません';

  @override
  String get statistics => '統計';

  @override
  String get unableToLoadViewFor => 'ビューを読み込めません';

  @override
  String get unabletoLoadData => 'データを読み込めません';

  @override
  String get language => '言語';

  @override
  String get clickOnAFieldToOpenIt => '圃場をクリックすると詳細が表示されます';

  @override
  String get clickOnASubfieldToOpenIt => '副圃場をクリックすると詳細が表示されます';

  @override
  String get assignLabelPlant => '植物にラベルを割り当てる';

  @override
  String get addMultipleLabels => '複数のラベルを追加する';

  @override
  String get info => '情報';

  @override
  String get mapView => 'マップビュー';

  @override
  String get farmName => '農場名';

  @override
  String get fieldName => '圃場名';

  @override
  String get subfieldName => '副圃場名';

  @override
  String get rowName => '列名';

  @override
  String get plantName => '植物名';

  @override
  String get plantLabel => '植物ラベル';

  @override
  String get soil => '土壌';

  @override
  String get management => '管理';

  @override
  String get area => '面積（m²）';

  @override
  String get length => '長さ(m)';

  @override
  String get position => '位置';

  @override
  String get lat => '緯度';

  @override
  String get lon => '経度';

  @override
  String get activeMaterials => '活物質';

  @override
  String get activeMaterial => '活性物質';

  @override
  String get note => '注記';

  @override
  String get editField => '編集フィールド';

  @override
  String get editSubfield => 'サブフィールドの編集';

  @override
  String get editRow => '行を編集';

  @override
  String get editPlant => '植物を編集';

  @override
  String get editExperiment => '試験の編集';

  @override
  String get itIsNotYetPossibleToUploadImagesFromDesktop =>
      'デスクトップから画像をアップロードすることはまだできません';

  @override
  String get aSensorForThisDeviceCouldNotBeCreatedOnTheServer =>
      'このデバイスのセンサーをサーバー上に作成できませんでした。';

  @override
  String get pleaseSetTheBandBata => 'バンドデータを設定してください';

  @override
  String get couldNotUploadPictureToServer => 'サーバーに画像をアップロードできませんでした。';

  @override
  String get couldNotTakePictureFromGallery => 'ギャラリーから写真を取得できませんでした';

  @override
  String get noDatafunctionAvailableForType => '次のタイプに使用できるデータ関数はありません:';

  @override
  String get from => 'から';

  @override
  String get to => 'まで';

  @override
  String get row => '列';

  @override
  String get sampling => 'サンプリング';

  @override
  String get images => '画像';

  @override
  String get machineries => '機械';

  @override
  String get charts => 'チャート';

  @override
  String get rows => '複数列';

  @override
  String get materials => '試料';

  @override
  String get irrigations => '灌漑';

  @override
  String get irrigation => '灌漑';

  @override
  String get plants => '植物';

  @override
  String get plant => '植物';

  @override
  String get subfields => '副圃場';

  @override
  String get operations => '運営';

  @override
  String get treatments => '処置';

  @override
  String get experiments => '実験';

  @override
  String get observations => '観察';

  @override
  String get thesis => '命題';

  @override
  String get thesisPlant => '植物用ラベル';

  @override
  String get measures => '対策';

  @override
  String get fieldsList => '圃場リスト';

  @override
  String get machines => '機械';

  @override
  String get map => '地図';

  @override
  String get list => 'リスト';

  @override
  String get deadPlant => 'Dead plant';

  @override
  String get noMaterial => '資料がありません';

  @override
  String get experiment => '実験';

  @override
  String get operation => '操作';

  @override
  String get observation => '観察';

  @override
  String get treatment => '処理';

  @override
  String get material => '材料';

  @override
  String get measure => '計測';

  @override
  String get subfield => '副圃場';

  @override
  String get field => '圃場';

  @override
  String get image => '画像';

  @override
  String get machinery => '機械';

  @override
  String get detectInsect => '粘着トラップで昆虫を検出';

  @override
  String get noCameraFound => 'カメラが見つかりません';

  @override
  String get noImageTaken => '画像は撮影されませんでした';

  @override
  String get noMessageAvailable => '利用可能なメッセージはありません';

  @override
  String get unknownError => '不明なエラー';

  @override
  String get detectInsectImageUpload => '昆虫画像アップロードを検出';

  @override
  String get uploadingImage => '画像をアップロードしています...';

  @override
  String get imageUploadedNoResponse => '画像はアップロードされましたが、サーバーからの応答がありません。';

  @override
  String get unableLoadImageId => 'ID の画像を読み込めません:';

  @override
  String get save => '保存';

  @override
  String get enterEditMode => '編集モードに入る';

  @override
  String get stillEditingGeometry => 'まだジオメトリを編集中です。';

  @override
  String get pleaseFinishEditingBeforeSaving => '保存する前に編集を終了してください。';

  @override
  String get unableGetToken => 'トークンを取得できません。';

  @override
  String get pleaseFillNecessaryParametersLogin => 'ログインするには必要なパラメータを入力してください。';

  @override
  String get cameraSettings => 'カメラの設定';

  @override
  String get configureCameraSettings => 'カメラ設定を構成する';

  @override
  String get addDeviceSensor => 'デバイスをセンサーとして追加';

  @override
  String get doYouWantLoadImages =>
      'デバイスを使用して画像を読み込みますか? その場合、デバイスはセンサーとして構成されます。';

  @override
  String get camera => 'カメラ';

  @override
  String get resolution => '決議';

  @override
  String get cameraResolution => 'カメラの解像度';

  @override
  String get frame => '枠';

  @override
  String get width => '幅';

  @override
  String get height => '高さ';

  @override
  String get widthNeedsToBeInteger => '幅は整数である必要があります';

  @override
  String get heightNeedsToBeInteger => '高さは整数である必要があります';

  @override
  String get color => 'カラー';

  @override
  String get createAccount => 'アカウントを作成';

  @override
  String get accountCreationRequestSentCheckYourEmail =>
      'アカウント作成リクエストを送信しました、詳細はEメールをご確認ください。';

  @override
  String get couldNotLoadSubfieldGeometry => '副圃場のジオメトリをロードできませんでした。';

  @override
  String get showFarmInfo => '農場の情報を表示';

  @override
  String get noFormAvailable => '名前に有効なフォームがありません ';

  @override
  String get showAllInformation => '要素に関連するすべての情報を表示する。';

  @override
  String get showAllInformationAlsoDuplicated =>
      'チェックすると、要素に関連するすべての情報が表示され、すでに重複しているものも表示されます（植物の農場や畑など）。';

  @override
  String get allowMapRotation => '地図の回転を許可する（実験的）';

  @override
  String get imageSuccessfullyUploaded => '画像が正常にアップロードされました。';

  @override
  String get savedSuccessfully => 'データが正常に保存されました。';

  @override
  String get couldNotGetCurrentLocation => '現在の位置を取得できませんでした。';

  @override
  String get locationServicesDisabled => '位置情報サービスが無効になっています。';

  @override
  String get locationPermissionsDenied => '位置情報の権限が拒否されました。';

  @override
  String get locationPermissionsPermanentlyDenied => '位置情報の権限が永久に拒否されました。';

  @override
  String get goHome => 'Go to farms\' list';

  @override
  String get goBack => 'Go to previous page';

  @override
  String get navigationAllPlants => 'すべての植物';

  @override
  String get navigationNamedPlants => '名前付き植物';

  @override
  String get legend => 'Legend';

  @override
  String get colorBy => '色による';

  @override
  String get labelClassic => 'Classic';

  @override
  String get labelMaterials => 'Materials';

  @override
  String get loadingMap => 'Loading map...';

  @override
  String get errorBuildingView => 'Error building view';

  @override
  String get assignMaterialTo => '材料を割り当てる';

  @override
  String get remove => '削除';

  @override
  String get selectAPlantOnTheMapToAssignMaterial => 'リストから植物を選択して材料を割り当てます';

  @override
  String get assignMaterialToAllSelected => '選択したすべてに材料を割り当てる';

  @override
  String get materialsSuccessfullyAssigned => '材料が正常に割り当てられました。';

  @override
  String get loadingMaterials => 'Loading materials...';

  @override
  String get errorLoadingMaterials => '材料の読み込みエラー';

  @override
  String get plantsSelectedLowercase => '植物が選択されました';

  @override
  String get reviewPendingAssignmentsBelowOrSelectMorePlantsOnMap =>
      '以下の保留中の割り当てを確認するか、マップでさらに植物を選択してください。';

  @override
  String get selectPlantsOnMapToAssignMaterial => 'マップ上の植物を選択して材料を割り当てます';

  @override
  String get pleaseSelectPlantsOnTheMapFirst => '最初にマップ上の植物を選択してください。';

  @override
  String assignMaterialToNSelectedPlants(Object count) {
    return '$count個の選択された植物に材料を割り当てます。';
  }

  @override
  String get pendingAssignments => '保留中の割り当て';

  @override
  String get removeAssignment => '割り当てを削除';

  @override
  String get saveMaterialAssignments => '材料の割り当てを保存';

  @override
  String get materialAssignmentsSavedSuccessfully => '材料の割り当てが正常に保存されました。';

  @override
  String get errorSavingSomeMaterialAssignments => '一部の材料の割り当ての保存中にエラーが発生しました。';

  @override
  String get chooseAMaterial => 'Choose a material';

  @override
  String get errorProcessingSomeAssignments => '一部の割り当ての処理中にエラーが発生しました。';

  @override
  String get plantsReportedDeadAndMaterialsAssignedSuccessfully =>
      '植物の枯死が報告され、材料が正常に割り当てられました。';

  @override
  String get reportDeathsAndAssignMaterials => '枯死を報告し、材料を割り当てる';

  @override
  String get assignLabelFromFile => 'ファイルからラベルを割り当てる';

  @override
  String get uploadCSV => 'Upload CSV File';

  @override
  String get processLabels => 'Process Labels';

  @override
  String get fileSelectedPrefix => 'File:';

  @override
  String get rowsFoundInCSV => 'rows found.';

  @override
  String get noFileSelectedPrompt => 'Select a CSV file to begin.';

  @override
  String get parsingCSV => 'Parsing CSV...';

  @override
  String get processingLabelsMessage => 'Processing labels...';

  @override
  String get labelsAssignedSuccessfullyFromFile =>
      'Labels assigned successfully from file.';

  @override
  String get errorAssigningLabelsFromFile =>
      'Error assigning labels from file.';

  @override
  String get errorParsingCSVFile => 'Error parsing CSV file.';

  @override
  String get invalidCSVFormat =>
      'Invalid CSV format. Expected columns: label, thesis, experiment.';

  @override
  String get noDataToProcess => 'No data to process.';

  @override
  String get selectAPlantFirst => 'Please select a plant first.';

  @override
  String get farmNotSelected => 'Farm not selected.';

  @override
  String get errorFetchingExperimentsList =>
      'Could not fetch experiments list.';

  @override
  String experimentNotFound(String experimentName) {
    return 'Experiment not found: $experimentName';
  }

  @override
  String get thesisPlantsForPrefix => 'Thesis Plants for';

  @override
  String get assignmentRemoved => 'Assignment removed successfully.';

  @override
  String get copyMaterial => 'Copy material';

  @override
  String get noPlantsFound => '植物が見つかりません。';

  @override
  String get pleaseSelectAFieldFirst => 'まずフィールドを選択してください。';

  @override
  String get confirmCopy => 'コピーの確認';

  @override
  String confirmCopyMaterial(Object fromPlant, Object toPlant) {
    return '本当に植物 $fromPlant から植物 $toPlant に資材をコピーしますか？';
  }

  @override
  String confirmCopyMaterialById(Object fromPlant, Object toPlant) {
    return '本当に植物ID $fromPlant から植物ID $toPlant に資材をコピーしますか？';
  }

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get noActiveMaterialsToCopy => '選択した植物にはコピーできるアクティブな資材がありません。';

  @override
  String errorRetrievingMaterials(Object error) {
    return '資材の取得中にエラーが発生しました: $error';
  }

  @override
  String materialNotFound(Object materialName) {
    return '名前が $materialName の資材が見つかりませんでした';
  }

  @override
  String errorCopyingMaterial(Object error) {
    return '資材のコピー中にエラーが発生しました: $error';
  }

  @override
  String get materialCopiedSuccessfully => '資材のコピーに成功しました';

  @override
  String get moveLabels => 'ラベルを移動する';

  @override
  String get moveLabelDialogTitle => 'ラベルを移動';

  @override
  String moveLabelConfirmationMessage(String label, String sourcePlantId,
      String targetPlantId, Object sourceLabel, Object targetLabel) {
    return 'ラベルを\"$sourceLabel\"から\"$targetLabel\"に移動しますか？';
  }

  @override
  String labelMoveConfirmed(String sourceLabel, String targetLabel) {
    return 'ラベルの移動：\"$sourceLabel\"から\"$targetLabel\"への移動が確認されました';
  }

  @override
  String processingLabelsForPlants(int plantCount) {
    return '$plantCount個の植物のラベルを処理中...';
  }

  @override
  String get addAndEditLabel => 'Add and edit Label';

  @override
  String get addLabel => 'Add Label';

  @override
  String get toggleSelectionPanel => 'Toggle Selection Panel';

  @override
  String get clearCache => 'キャッシュをクリア';

  @override
  String get cacheCompletelyCleared => 'キャッシュが完全にクリアされました';

  @override
  String get noCacheCleared => 'クリアされたキャッシュはありません';

  @override
  String cacheClearedFor(String storeName) {
    return '';
  }

  @override
  String get showFieldsAs => '';

  @override
  String get rowsFilterAs => 'Rows filter as';

  @override
  String get singleRowFilter =>
      'Single combobox (select only one row at a time)';

  @override
  String get multiRowFilter =>
      'Multi combobox (select multiple rows at a time)';

  @override
  String get takePicture => 'Take picture';

  @override
  String get itIsNotPossibleTakeImageFromDesktop =>
      'It is not possible to take image from desktop';

  @override
  String get takeFieldPicture => 'Take field picture';

  @override
  String get takePlantPicture => 'Take plant picture';

  @override
  String get resetPassword => 'Forgotten your password? Reset it';

  @override
  String selectedPlantNumber(int count) {
    return 'Selected plant number: $count';
  }

  @override
  String get selectRows => 'Select rows';

  @override
  String get allRows => 'All rows';

  @override
  String selectedRow(String value) {
    return 'Row $value';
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
