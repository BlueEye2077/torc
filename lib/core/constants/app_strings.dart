class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Torc';
  static const String appVersionLabel = 'V1.0 · 2026';

  // Routing
  static const String unknownRoute = 'Unknown Route';

  // Onboarding
  static const String onboardingTagline =
      'Identify any automotive part, instantly.';
  static const String getStarted = 'GET STARTED';
  static const String continueText = 'CONTINUE';
  static const String howItWorks = 'HOW IT WORKS';

  // Onboarding — How It Works Steps
  static const String stepOneNumber = '01';
  static const String stepOneTitle = 'POINT';
  static const String stepOneDescription =
      'Frame any car part with your camera.';

  static const String stepTwoNumber = '02';
  static const String stepTwoTitle = 'SCAN';
  static const String stepTwoDescription =
      'AI analyses geometry and part markings.';

  static const String stepThreeNumber = '03';
  static const String stepThreeTitle = 'IDENTIFY';
  static const String stepThreeDescription =
      'Get OEM part number, specs, and fitment.';

  // Onboarding — Camera Permission
  static const String cameraRequired = 'Camera Required';
  static const String cameraPermissionDescription =
      'Torc uses your camera to photograph parts. All scans stay on your device — nothing is transmitted.';
  static const String allowAndBegin = "LET'S GO!";

  // Home / Scan
  static const String statusReady = 'READY';
  static const String brandPrefix = 'Tor';
  static const String brandAccentLetter = 'C';
  static const String brandDot = '.';
  static const String capture = 'CAPTURE';
  static const String uploadArrow = '↑';
  static const String chooseFromLibrary = 'CHOOSE FROM LIBRARY';
  static const String homeVersionLabel = 'V1.0 · ON-DEVICE WASM';
  static const String trySampleParts = 'OR TRY A SAMPLE';
  static const String sampleLabelSparkPlug = 'PLUG';
  static const String sampleLabelBattery = 'BATTERY';
  static const String sampleLabelCaliper = 'CALIPER';
  static const String sampleLabelAlternator = 'ALTERNATOR';
  static const String sampleLabelCoffeeCup = 'COFFEE';
  static String trySampleLabel(String label) => 'Try sample $label';
  static const String cropPartTitle = 'FRAME THE PART';
  static const String cropApply = 'APPLY';
  static const String cropRotateLeft = 'ROTATE LEFT';
  static const String cropRotateRight = 'ROTATE RIGHT';
  static const String statusAnalyzing = 'ANALYZING';
  static const String identifyingPart = 'IDENTIFYING PART';
  static const String analyzingSubtitle = 'ON-DEVICE · NEURAL ENGINE';
  static const String cancel = 'CANCEL';

  // Home / Scan Result
  static const String statusIdentified = 'IDENTIFIED';
  static const String confidence = 'CONFIDENCE';
  static const String partCode = 'PART CODE';
  static const String searchThisPart = 'SEARCH THIS PART';
  static const String rightArrow = '→';
  static const String newScan = 'NEW SCAN';

  // Home / Scan Low Confidence
  static const String statusLowConfidence = 'LOW CONFIDENCE';
  static const String lowConfidenceTitle = 'Uncertain Match';
  static const String lowConfidenceSubtitle =
      'Confidence is too low for an automatic match. Try cropping closer or improving lighting, or pick a likely match below.';
  static const String topCandidates = 'TOP CANDIDATES';
  static const String scanAgain = 'SCAN AGAIN';
  static const String backToCandidates = 'BACK TO CANDIDATES';
  static const String saveToLibrary = 'SAVE TO LIBRARY';
  static const String savingToLibrary = 'SAVING...';
  static const String savedToLibrary = 'SAVED TO LIBRARY';

  // Bottom Navigation
  static const String navCamera = 'CAMERA';
  static const String navLibrary = 'LIBRARY';
  static const String navSystem = 'SYSTEM';

  // Library
  static const String libraryTitle = 'Library';
  static const String scanSingular = 'SCAN';
  static const String scansPlural = 'SCANS';
  static const String libraryColPart = 'PART';
  static const String libraryColConf = 'CONF';
  static const String libraryColLogged = 'LOGGED';
  static const String libraryEmptyTitle = 'NO SCANS LOGGED';
  static const String libraryEmptySubtitle =
      'Parts you identify with Torc are logged here automatically.';
  static const String libraryScanPart = 'SCAN A PART';
  static const String libraryDelete = 'DELETE';
  static const String libraryRetry = 'RETRY';
  static const String libraryErrorTitle = 'Library Error';
  static const String backToLibrary = 'BACK TO LIBRARY';
  static const String loggedSeparator = ' · ';

  // System
  static const String systemTitle = 'System';
  static const String systemStatusOnDevice = 'ON-DEVICE';
  static const String systemSectionNeuralEngine = '01 · NEURAL ENGINE';
  static const String systemSectionLocalStorage = '02 · LOCAL STORAGE';
  static const String systemSectionPreferences = '03 · PREFERENCES';
  static const String systemSectionAbout = '04 · ABOUT';
  static const String systemRuntimeLabel = 'RUNTIME';
  static const String systemRuntimeValue = 'LiteRT.js · WASM';
  static const String systemInputTensorLabel = 'INPUT TENSOR';
  static const String systemInputTensorValue = '224 × 224 · Float32';
  static const String systemCatalogLabel = 'CATALOG';
  static const String systemBrowseSupportedParts = 'BROWSE SUPPORTED PARTS';
  static const String systemLoggedScansLabel = 'LOGGED SCANS';
  static const String systemDiskUsageLabel = 'DISK USAGE';
  static const String systemClearLibrary = 'CLEAR SCAN LIBRARY';
  static const String systemClearingLibrary = 'CLEARING...';
  static const String systemClearDialogTitle = 'Clear Scan Library?';
  static const String systemClearDialogConfirm = 'CLEAR ALL';
  static const String confirmActionBadge = 'CONFIRM ACTION';
  static const String systemAutoSaveTitle = 'Auto-Save Scans';
  static const String systemAutoSaveSubtitle =
      'Automatically log every identified part to Library.';
  static const String systemHowItWorksTitle = 'How It Works';
  static const String systemHowItWorksSubtitle =
      'Review the 3-step part identification guide.';
  static const String systemAboutVersion = 'V1.0 · ON-DEVICE · 2026';
  static const String systemAboutPrivacy =
      '100% OFFLINE — All image analysis and scan history stay strictly on your device. Nothing is transmitted.';
  static const String systemErrorTitle = 'System Error';
  static const String errorSavePreference =
      'Could not save preference. Please try again.';
  static const String errorStorageAccessFailed =
      'Could not access local storage. Please try again.';
  static const String supportedPartsTitle = 'Supported Parts';
  static const String supportedPartsAll = 'ALL';
  static const String partSingular = 'PART';
  static const String partsPlural = 'PARTS';
  static const String systemSingular = 'SYSTEM';
  static const String systemsPlural = 'SYSTEMS';
  static const String gotIt = 'GOT IT';

  static String systemClearDialogMessage(String scansLabel, String sizeLabel) =>
      'This will permanently remove $scansLabel ($sizeLabel) and all saved thumbnails from this device.';

  // Errors
  static const String errorBadge = 'SYSTEM ALERT';
  static const String errorCodeTag = 'ERR';
  static const String errorDialogTitle = 'Scan Interrupted';
  static const String errorBrowserTitle = 'Unable to Open Link';
  static const String dismiss = 'DISMISS';
  static const String closeCross = '×';
  static const String errorCameraDenied =
      'Camera permission denied. Please allow camera access in Settings.';
  static const String errorPhotoDenied =
      'Photo library permission denied. Please allow photo access in Settings.';
  static const String errorAccessRestricted =
      'Camera or photo access is restricted on this device.';
  static const String errorInvalidImage =
      'The selected image is corrupted or unsupported.';
  static const String errorImagePickFailed =
      'Unable to select image. Please try again.';
  static const String errorImageDecodeFailed =
      'Failed to decode the image. Please choose another photo.';
  static const String errorModelLoadFailed =
      'Failed to load the AI recognition model. Please restart the app.';
  static const String errorInferenceFailed =
      'Failed to analyze the part. Please try again.';
  static const String errorMetadataNotFound =
      'Part identified, but catalog details could not be found.';
  static const String errorInvalidData =
      'Unable to read local part catalog data.';
  static const String errorUnexpected =
      'Something went wrong. Please try again.';
  static const String errorLaunchBrowser =
      'Could not open web browser. Please try again.';
  static const String errorImageSaveFailed =
      'Could not save the scanned image to device storage.';
}
