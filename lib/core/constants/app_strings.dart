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
  static const String homeVersionLabel = 'V1.0 · ON-DEVICE';
  static const String cropPartTitle = 'FRAME THE PART';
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
  static const String errorImageReadFailed =
      'Could not read the selected image file.';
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
  static const String errorDatabaseFailed =
      'Could not access local scan library. Please try again.';
  static const String errorImageSaveFailed =
      'Could not save the scanned image to device storage.';
}
