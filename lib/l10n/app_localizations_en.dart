// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AgroCare';

  @override
  String get tagline => 'Smart Farming, Healthier Crops!';

  @override
  String get description =>
      'Identify crop diseases, discover treatments, and get reliable farming advice — even offline.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get welcomeFooter => 'Growing a healthier future together 🌱';

  @override
  String get home => 'Home';

  @override
  String get cropSelection => 'Select Crop';

  @override
  String get diseaseDetection => 'Disease Detection';

  @override
  String get myReports => 'My Reports';

  @override
  String get reportIssue => 'Report a New Issue';

  @override
  String get settings => 'Settings';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get adminReports => 'Admin Report Management';

  @override
  String get tomato => 'Tomato';

  @override
  String get potato => 'Potato';

  @override
  String get maize => 'Maize';

  @override
  String get symptoms => 'Symptoms';

  @override
  String get treatment => 'Treatment';

  @override
  String get diseaseDescription => 'Disease Description';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseGallery => 'Choose from Gallery';

  @override
  String get submit => 'Submit';

  @override
  String get cancel => 'Cancel';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get amharic => 'Amharic';

  @override
  String get welcomeLogin => 'Welcome to AgroCare!';

  @override
  String get loginTagline => 'Your crops deserve the best care.';

  @override
  String get loginTitle => 'Login to your account';

  @override
  String get emailAddress => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get login => 'Login';

  @override
  String get or => 'OR';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get enterCredentials => 'Please enter your email and password.';

  @override
  String get welcomeFarmer => 'Welcome, Farmer!';

  @override
  String get smartFarmingCompanion => 'Your smart farming companion.';

  @override
  String get keepCropsHealthy => 'Keep Your Crops Healthy!';

  @override
  String get identifyCropDiseases =>
      'Identify crop diseases and get helpful farming advice.';

  @override
  String get exploreAgroCare => 'Explore AgroCare';

  @override
  String get selectYourCrop => 'Select Your Crop';

  @override
  String get chooseCropToExamine => 'Choose the crop you want to examine.';

  @override
  String get detectCropDisease => 'Detect Crop Disease';

  @override
  String get takeUploadCropImage => 'Take or upload a crop image.';

  @override
  String get cropHealth => 'Crop Health';

  @override
  String get maintainHealthyCrops => 'Learn how to maintain healthy crops.';

  @override
  String get reportNewIssue => 'Report a New Issue';

  @override
  String get reportUnfamiliarCropProblem =>
      'Report an unfamiliar crop disease or problem.';

  @override
  String get viewSubmittedReports => 'View your submitted crop issue reports.';

  @override
  String selectedCrop(Object cropName) {
    return 'Selected Crop: $cropName';
  }

  @override
  String get cropPhotoPlaceholder => 'Your crop photo will appear here';

  @override
  String get analyzeImage => 'Analyse Image';

  @override
  String get analyzingImage => 'Analyzing Image...';

  @override
  String get imageGuidance =>
      'For better results, take a clear photo of the crop leaf in good lighting.';

  @override
  String get selectImageFirst => 'Please select or take a photo first.';

  @override
  String get couldNotSelectImage => 'Could not select image.';

  @override
  String get cropMismatch => 'Crop Mismatch';

  @override
  String cropMismatchMessage(Object selectedCrop, Object predictedCrop) {
    return 'You selected $selectedCrop, but the AI predicts that this photo may be $predictedCrop. Please check the photo and select the correct crop.';
  }

  @override
  String get ok => 'OK';

  @override
  String get unableIdentifyDisease => 'Unable to identify disease';

  @override
  String analysisFailed(Object error) {
    return 'Analysis failed: $error';
  }

  @override
  String get diagnosisResult => 'Diagnosis Result';

  @override
  String get analysisComplete => 'Analysis Complete';

  @override
  String get selectedCropLabel => 'Selected Crop';

  @override
  String get detectedCondition => 'Detected Condition';

  @override
  String get modelConfidence => 'Model Confidence';

  @override
  String get aboutCondition => 'About the Condition';

  @override
  String get recommendedAction => 'Recommended Action';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get adminManageReports => 'Admin - Manage Reports';

  @override
  String get noReportsSubmitted => 'No reports have been submitted yet.';

  @override
  String get dateLabel => 'Date';

  @override
  String get reportStatus => 'Report Status';

  @override
  String get pending => 'Pending';

  @override
  String get underReview => 'Under Review';

  @override
  String get reviewed => 'Reviewed';

  @override
  String statusUpdatedTo(Object status) {
    return 'Report status updated to $status';
  }

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get welcomeAdministrator => 'Welcome, Administrator!';

  @override
  String get reportsOverview => 'Here is an overview of crop issue reports.';

  @override
  String get reportStatistics => 'Report Statistics';

  @override
  String get totalReports => 'Total Reports';

  @override
  String get couldNotLoadStatistics => 'Could not load report statistics.';

  @override
  String get manageCropReports => 'Manage Crop Reports';

  @override
  String get reportIssueIntroTitle => 'Found an unfamiliar crop problem?';

  @override
  String get reportIssueIntroDescription =>
      'Send us a photo and describe the issue. Your report will be saved on your device.';

  @override
  String get selectCropLabel => 'Select Crop';

  @override
  String get chooseCropHint => 'Choose a crop';

  @override
  String get selectCropValidation => 'Please select a crop.';

  @override
  String get uploadCropImage => 'Upload Crop Image';

  @override
  String get noImageSelected => 'No image selected';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get describeProblem => 'Describe the Problem';

  @override
  String get describeProblemHint => 'Describe the symptoms you noticed...';

  @override
  String get describeProblemValidation => 'Please describe the problem.';

  @override
  String get pleaseSelectImage => 'Please select an image.';

  @override
  String get reportSavedSuccess => 'Your report has been saved successfully!';

  @override
  String couldNotSaveReport(Object error) {
    return 'Could not save report: $error';
  }

  @override
  String get saving => 'Saving...';

  @override
  String get submitReport => 'Submit Report';

  @override
  String get myReportsLoadError => 'Could not load your reports.';

  @override
  String get noReportsYet => 'No Reports Yet';

  @override
  String get submittedReportsAppear =>
      'Your submitted reports will appear here.';

  @override
  String get submittedLabel => 'Submitted:';
}
