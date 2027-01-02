import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AgroCare'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Smart Farming, Healthier Crops!'**
  String get tagline;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Identify crop diseases, discover treatments, and get reliable farming advice — even offline.'**
  String get description;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @welcomeFooter.
  ///
  /// In en, this message translates to:
  /// **'Growing a healthier future together 🌱'**
  String get welcomeFooter;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @cropSelection.
  ///
  /// In en, this message translates to:
  /// **'Select Crop'**
  String get cropSelection;

  /// No description provided for @diseaseDetection.
  ///
  /// In en, this message translates to:
  /// **'Disease Detection'**
  String get diseaseDetection;

  /// No description provided for @myReports.
  ///
  /// In en, this message translates to:
  /// **'My Reports'**
  String get myReports;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report a New Issue'**
  String get reportIssue;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminReports.
  ///
  /// In en, this message translates to:
  /// **'Admin Report Management'**
  String get adminReports;

  /// No description provided for @tomato.
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get tomato;

  /// No description provided for @potato.
  ///
  /// In en, this message translates to:
  /// **'Potato'**
  String get potato;

  /// No description provided for @maize.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get maize;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get symptoms;

  /// No description provided for @treatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get treatment;

  /// No description provided for @diseaseDescription.
  ///
  /// In en, this message translates to:
  /// **'Disease Description'**
  String get diseaseDescription;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseGallery;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @amharic.
  ///
  /// In en, this message translates to:
  /// **'Amharic'**
  String get amharic;

  /// No description provided for @welcomeLogin.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AgroCare!'**
  String get welcomeLogin;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Your crops deserve the best care.'**
  String get loginTagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Login to your account'**
  String get loginTitle;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailAddress;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @enterCredentials.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email and password.'**
  String get enterCredentials;

  /// No description provided for @welcomeFarmer.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Farmer!'**
  String get welcomeFarmer;

  /// No description provided for @smartFarmingCompanion.
  ///
  /// In en, this message translates to:
  /// **'Your smart farming companion.'**
  String get smartFarmingCompanion;

  /// No description provided for @keepCropsHealthy.
  ///
  /// In en, this message translates to:
  /// **'Keep Your Crops Healthy!'**
  String get keepCropsHealthy;

  /// No description provided for @identifyCropDiseases.
  ///
  /// In en, this message translates to:
  /// **'Identify crop diseases and get helpful farming advice.'**
  String get identifyCropDiseases;

  /// No description provided for @exploreAgroCare.
  ///
  /// In en, this message translates to:
  /// **'Explore AgroCare'**
  String get exploreAgroCare;

  /// No description provided for @selectYourCrop.
  ///
  /// In en, this message translates to:
  /// **'Select Your Crop'**
  String get selectYourCrop;

  /// No description provided for @chooseCropToExamine.
  ///
  /// In en, this message translates to:
  /// **'Choose the crop you want to examine.'**
  String get chooseCropToExamine;

  /// No description provided for @detectCropDisease.
  ///
  /// In en, this message translates to:
  /// **'Detect Crop Disease'**
  String get detectCropDisease;

  /// No description provided for @takeUploadCropImage.
  ///
  /// In en, this message translates to:
  /// **'Take or upload a crop image.'**
  String get takeUploadCropImage;

  /// No description provided for @cropHealth.
  ///
  /// In en, this message translates to:
  /// **'Crop Health'**
  String get cropHealth;

  /// No description provided for @maintainHealthyCrops.
  ///
  /// In en, this message translates to:
  /// **'Learn how to maintain healthy crops.'**
  String get maintainHealthyCrops;

  /// No description provided for @reportNewIssue.
  ///
  /// In en, this message translates to:
  /// **'Report a New Issue'**
  String get reportNewIssue;

  /// No description provided for @reportUnfamiliarCropProblem.
  ///
  /// In en, this message translates to:
  /// **'Report an unfamiliar crop disease or problem.'**
  String get reportUnfamiliarCropProblem;

  /// No description provided for @viewSubmittedReports.
  ///
  /// In en, this message translates to:
  /// **'View your submitted crop issue reports.'**
  String get viewSubmittedReports;

  /// No description provided for @selectedCrop.
  ///
  /// In en, this message translates to:
  /// **'Selected Crop: {cropName}'**
  String selectedCrop(Object cropName);

  /// No description provided for @cropPhotoPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your crop photo will appear here'**
  String get cropPhotoPlaceholder;

  /// No description provided for @analyzeImage.
  ///
  /// In en, this message translates to:
  /// **'Analyse Image'**
  String get analyzeImage;

  /// No description provided for @analyzingImage.
  ///
  /// In en, this message translates to:
  /// **'Analyzing Image...'**
  String get analyzingImage;

  /// No description provided for @imageGuidance.
  ///
  /// In en, this message translates to:
  /// **'For better results, take a clear photo of the crop leaf in good lighting.'**
  String get imageGuidance;

  /// No description provided for @selectImageFirst.
  ///
  /// In en, this message translates to:
  /// **'Please select or take a photo first.'**
  String get selectImageFirst;

  /// No description provided for @couldNotSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Could not select image.'**
  String get couldNotSelectImage;

  /// No description provided for @cropMismatch.
  ///
  /// In en, this message translates to:
  /// **'Crop Mismatch'**
  String get cropMismatch;

  /// No description provided for @cropMismatchMessage.
  ///
  /// In en, this message translates to:
  /// **'You selected {selectedCrop}, but the AI predicts that this photo may be {predictedCrop}. Please check the photo and select the correct crop.'**
  String cropMismatchMessage(Object selectedCrop, Object predictedCrop);

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @unableIdentifyDisease.
  ///
  /// In en, this message translates to:
  /// **'Unable to identify disease'**
  String get unableIdentifyDisease;

  /// No description provided for @analysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed: {error}'**
  String analysisFailed(Object error);

  /// No description provided for @diagnosisResult.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis Result'**
  String get diagnosisResult;

  /// No description provided for @analysisComplete.
  ///
  /// In en, this message translates to:
  /// **'Analysis Complete'**
  String get analysisComplete;

  /// No description provided for @selectedCropLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected Crop'**
  String get selectedCropLabel;

  /// No description provided for @detectedCondition.
  ///
  /// In en, this message translates to:
  /// **'Detected Condition'**
  String get detectedCondition;

  /// No description provided for @modelConfidence.
  ///
  /// In en, this message translates to:
  /// **'Model Confidence'**
  String get modelConfidence;

  /// No description provided for @aboutCondition.
  ///
  /// In en, this message translates to:
  /// **'About the Condition'**
  String get aboutCondition;

  /// No description provided for @recommendedAction.
  ///
  /// In en, this message translates to:
  /// **'Recommended Action'**
  String get recommendedAction;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @adminManageReports.
  ///
  /// In en, this message translates to:
  /// **'Admin - Manage Reports'**
  String get adminManageReports;

  /// No description provided for @noReportsSubmitted.
  ///
  /// In en, this message translates to:
  /// **'No reports have been submitted yet.'**
  String get noReportsSubmitted;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @reportStatus.
  ///
  /// In en, this message translates to:
  /// **'Report Status'**
  String get reportStatus;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @underReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get underReview;

  /// No description provided for @reviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reviewed;

  /// No description provided for @statusUpdatedTo.
  ///
  /// In en, this message translates to:
  /// **'Report status updated to {status}'**
  String statusUpdatedTo(Object status);

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @welcomeAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Welcome, Administrator!'**
  String get welcomeAdministrator;

  /// No description provided for @reportsOverview.
  ///
  /// In en, this message translates to:
  /// **'Here is an overview of crop issue reports.'**
  String get reportsOverview;

  /// No description provided for @reportStatistics.
  ///
  /// In en, this message translates to:
  /// **'Report Statistics'**
  String get reportStatistics;

  /// No description provided for @totalReports.
  ///
  /// In en, this message translates to:
  /// **'Total Reports'**
  String get totalReports;

  /// No description provided for @couldNotLoadStatistics.
  ///
  /// In en, this message translates to:
  /// **'Could not load report statistics.'**
  String get couldNotLoadStatistics;

  /// No description provided for @manageCropReports.
  ///
  /// In en, this message translates to:
  /// **'Manage Crop Reports'**
  String get manageCropReports;

  /// No description provided for @reportIssueIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Found an unfamiliar crop problem?'**
  String get reportIssueIntroTitle;

  /// No description provided for @reportIssueIntroDescription.
  ///
  /// In en, this message translates to:
  /// **'Send us a photo and describe the issue. Your report will be saved on your device.'**
  String get reportIssueIntroDescription;

  /// No description provided for @selectCropLabel.
  ///
  /// In en, this message translates to:
  /// **'Select Crop'**
  String get selectCropLabel;

  /// No description provided for @chooseCropHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a crop'**
  String get chooseCropHint;

  /// No description provided for @selectCropValidation.
  ///
  /// In en, this message translates to:
  /// **'Please select a crop.'**
  String get selectCropValidation;

  /// No description provided for @uploadCropImage.
  ///
  /// In en, this message translates to:
  /// **'Upload Crop Image'**
  String get uploadCropImage;

  /// No description provided for @noImageSelected.
  ///
  /// In en, this message translates to:
  /// **'No image selected'**
  String get noImageSelected;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @describeProblem.
  ///
  /// In en, this message translates to:
  /// **'Describe the Problem'**
  String get describeProblem;

  /// No description provided for @describeProblemHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the symptoms you noticed...'**
  String get describeProblemHint;

  /// No description provided for @describeProblemValidation.
  ///
  /// In en, this message translates to:
  /// **'Please describe the problem.'**
  String get describeProblemValidation;

  /// No description provided for @pleaseSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Please select an image.'**
  String get pleaseSelectImage;

  /// No description provided for @reportSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your report has been saved successfully!'**
  String get reportSavedSuccess;

  /// No description provided for @couldNotSaveReport.
  ///
  /// In en, this message translates to:
  /// **'Could not save report: {error}'**
  String couldNotSaveReport(Object error);

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get submitReport;

  /// No description provided for @myReportsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your reports.'**
  String get myReportsLoadError;

  /// No description provided for @noReportsYet.
  ///
  /// In en, this message translates to:
  /// **'No Reports Yet'**
  String get noReportsYet;

  /// No description provided for @submittedReportsAppear.
  ///
  /// In en, this message translates to:
  /// **'Your submitted reports will appear here.'**
  String get submittedReportsAppear;

  /// No description provided for @submittedLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitted:'**
  String get submittedLabel;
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
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
