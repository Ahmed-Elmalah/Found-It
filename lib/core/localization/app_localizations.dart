import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
/// import 'localization/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @chooseCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your city'**
  String get chooseCityTitle;

  /// No description provided for @chooseCitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your city to see nearby reports.'**
  String get chooseCitySubtitle;

  /// No description provided for @locationRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Required:'**
  String get locationRequiredTitle;

  /// No description provided for @locationRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Please select a city to continue.'**
  String get locationRequiredMessage;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'FOUND IT'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Lost something? Let’s bring it back.'**
  String get appTagline;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingFindTitle.
  ///
  /// In en, this message translates to:
  /// **'Find what you lost'**
  String get onboardingFindTitle;

  /// No description provided for @onboardingFindBody.
  ///
  /// In en, this message translates to:
  /// **'Search reports in your city and filter by category and date.'**
  String get onboardingFindBody;

  /// No description provided for @onboardingReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report what you found'**
  String get onboardingReportTitle;

  /// No description provided for @onboardingReportBody.
  ///
  /// In en, this message translates to:
  /// **'Publish a report with photos and details so the owner can reach you.'**
  String get onboardingReportBody;

  /// No description provided for @onboardingChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat and get it back'**
  String get onboardingChatTitle;

  /// No description provided for @onboardingChatBody.
  ///
  /// In en, this message translates to:
  /// **'Message the other side inside the app and arrange a safe handover.'**
  String get onboardingChatBody;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get noAccount;

  /// No description provided for @signUpLink.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpLink;

  /// No description provided for @invalidCredentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Credentials:'**
  String get invalidCredentialsTitle;

  /// No description provided for @invalidCredentialsMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your email and password.'**
  String get invalidCredentialsMessage;

  /// No description provided for @connectionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection error:'**
  String get connectionErrorTitle;

  /// No description provided for @connectionErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get connectionErrorMessage;

  /// No description provided for @genericErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong:'**
  String get genericErrorTitle;

  /// No description provided for @genericErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get genericErrorMessage;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get fullNameHint;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'10 1234 5678'**
  String get phoneHint;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get addressHint;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHelper;

  /// No description provided for @createAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountButton;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @logInLink.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logInLink;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get nameTooShort;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Egyptian mobile number'**
  String get invalidPhone;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @registrationFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration Failed:'**
  String get registrationFailedTitle;

  /// No description provided for @emailInUseMessage.
  ///
  /// In en, this message translates to:
  /// **'An account with this email address already exists.'**
  String get emailInUseMessage;

  /// No description provided for @weakPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak password:'**
  String get weakPasswordTitle;

  /// No description provided for @weakPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password.'**
  String get weakPasswordMessage;

  /// No description provided for @myReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Reports'**
  String get myReportsTitle;

  /// No description provided for @tabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tabAll;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get tabMatching;

  /// No description provided for @tabRecovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered'**
  String get tabRecovered;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusMatching.
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get statusMatching;

  /// No description provided for @statusRecovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered'**
  String get statusRecovered;

  /// No description provided for @typeLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get typeLost;

  /// No description provided for @typeFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get typeFound;

  /// No description provided for @noReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get noReportsTitle;

  /// No description provided for @noReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reports you publish will appear here.'**
  String get noReportsSubtitle;

  /// No description provided for @createReport.
  ///
  /// In en, this message translates to:
  /// **'Create report'**
  String get createReport;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteReport.
  ///
  /// In en, this message translates to:
  /// **'Delete Report'**
  String get deleteReport;

  /// No description provided for @reportDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report deleted successfully'**
  String get reportDeletedSuccess;

  /// No description provided for @reportUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report updated successfully'**
  String get reportUpdatedSuccess;

  /// No description provided for @locationSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get locationSeparator;

  /// No description provided for @deleteReportDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this report?'**
  String get deleteReportDialogTitle;

  /// No description provided for @deleteReportDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Your report will be removed from public search results.'**
  String get deleteReportDialogMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get confirmDelete;

  /// No description provided for @editReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Report'**
  String get editReportTitle;

  /// No description provided for @reportTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reportTitleLabel;

  /// No description provided for @reportTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Black leather wallet'**
  String get reportTitleHint;

  /// No description provided for @reportTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Report type'**
  String get reportTypeLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area / District'**
  String get areaLabel;

  /// No description provided for @selectArea.
  ///
  /// In en, this message translates to:
  /// **'Select area'**
  String get selectArea;

  /// No description provided for @itemDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get itemDateLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add details that help identify the item...'**
  String get descriptionHint;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @titleTooShort.
  ///
  /// In en, this message translates to:
  /// **'Title must be at least 3 characters'**
  String get titleTooShort;

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title must be at most 50 characters'**
  String get titleTooLong;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfile;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @activitySection.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activitySection;

  /// No description provided for @savedReports.
  ///
  /// In en, this message translates to:
  /// **'Saved Reports'**
  String get savedReports;

  /// No description provided for @potentialMatches.
  ///
  /// In en, this message translates to:
  /// **'Potential Matches'**
  String get potentialMatches;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSection;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select city'**
  String get selectCity;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutButton;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmMessage;

  /// No description provided for @profileUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdatedSuccess;

  /// No description provided for @cityUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'City updated successfully'**
  String get cityUpdatedSuccess;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get appVersion;

  /// No description provided for @viewMyReports.
  ///
  /// In en, this message translates to:
  /// **'My Reports'**
  String get viewMyReports;

  /// No description provided for @reportType.
  ///
  /// In en, this message translates to:
  /// **'Report type'**
  String get reportType;

  /// No description provided for @lost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get lost;

  /// No description provided for @found.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get found;

  /// No description provided for @itemTitle.
  ///
  /// In en, this message translates to:
  /// **'Item title'**
  String get itemTitle;

  /// No description provided for @itemTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Black leather wallet'**
  String get itemTitleHint;

  /// No description provided for @itemTitleCounter.
  ///
  /// In en, this message translates to:
  /// **'{count}/50'**
  String itemTitleCounter(int count);

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @locationDistrict.
  ///
  /// In en, this message translates to:
  /// **'Location (district)'**
  String get locationDistrict;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select district'**
  String get selectDistrict;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @photoCounter.
  ///
  /// In en, this message translates to:
  /// **'{count}/4'**
  String photoCounter(int count);

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addPhoto;

  /// No description provided for @photoHint.
  ///
  /// In en, this message translates to:
  /// **'JPG or PNG, up to 10 MB each. Add 1 to 4 photos.'**
  String get photoHint;

  /// No description provided for @photoHintOptional.
  ///
  /// In en, this message translates to:
  /// **'JPG or PNG, up to 10 MB each. Up to 4 photos.'**
  String get photoHintOptional;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get submitReport;

  /// No description provided for @categoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get categoryRequired;

  /// No description provided for @districtRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a district'**
  String get districtRequired;

  /// No description provided for @photosRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add at least 1 photo'**
  String get photosRequired;

  /// No description provided for @photosOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional for lost items, but a photo helps people recognize it.'**
  String get photosOptionalHint;

  /// No description provided for @createReportPrefilledNote.
  ///
  /// In en, this message translates to:
  /// **'Filled in from your description. Check it before you submit.'**
  String get createReportPrefilledNote;

  /// No description provided for @invalidFileType.
  ///
  /// In en, this message translates to:
  /// **'Only JPG and PNG files are allowed'**
  String get invalidFileType;

  /// No description provided for @invalidFileSize.
  ///
  /// In en, this message translates to:
  /// **'File size must be under 10 MB'**
  String get invalidFileSize;

  /// No description provided for @requiredFieldsBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Required Fields:'**
  String get requiredFieldsBannerTitle;

  /// No description provided for @requiredFieldsBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Title, category, and location are required.'**
  String get requiredFieldsBannerMessage;

  /// No description provided for @invalidFileBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid File:'**
  String get invalidFileBannerTitle;

  /// No description provided for @invalidFileBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Please upload image files (JPG/PNG) under 10 MB.'**
  String get invalidFileBannerMessage;

  /// No description provided for @photoRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get photoRejected;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @reportCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Created Successfully!'**
  String get reportCreatedTitle;

  /// No description provided for @reportCreatedId.
  ///
  /// In en, this message translates to:
  /// **'Your report ID is {id}'**
  String reportCreatedId(String id);

  /// No description provided for @reportActiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Your report is Active and listed for matching.'**
  String get reportActiveMessage;

  /// No description provided for @viewMyReport.
  ///
  /// In en, this message translates to:
  /// **'View my report'**
  String get viewMyReport;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @notLoggedInTitle.
  ///
  /// In en, this message translates to:
  /// **'Login Required:'**
  String get notLoggedInTitle;

  /// No description provided for @notLoggedInMessage.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to create a report.'**
  String get notLoggedInMessage;

  /// No description provided for @invalidDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid Data:'**
  String get invalidDataTitle;

  /// No description provided for @invalidDataMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check the entered report details.'**
  String get invalidDataMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we’ll send you a link to reset it.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendResetLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkButton;

  /// No description provided for @rememberedIt.
  ///
  /// In en, this message translates to:
  /// **'Remembered it?'**
  String get rememberedIt;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @resetComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Password reset will be available soon.'**
  String get resetComingSoon;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}. Open it to activate your account.'**
  String verifyEmailBody(String email);

  /// No description provided for @verifiedButton.
  ///
  /// In en, this message translates to:
  /// **'I’ve verified my email'**
  String get verifiedButton;

  /// No description provided for @resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get resendEmail;

  /// No description provided for @resendEmailIn.
  ///
  /// In en, this message translates to:
  /// **'Resend email · {time}'**
  String resendEmailIn(String time);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get navReport;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity in {city}'**
  String homeRecentActivity(String city);

  /// No description provided for @homeFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeFilterAll;

  /// No description provided for @homeFilterLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get homeFilterLost;

  /// No description provided for @homeFilterFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get homeFilterFound;

  /// No description provided for @homeHeroTag.
  ///
  /// In en, this message translates to:
  /// **'✨ Quick Action'**
  String get homeHeroTag;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Lost something? Let’s bring it back.'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroButton.
  ///
  /// In en, this message translates to:
  /// **'Report now'**
  String get homeHeroButton;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports yet in {city}'**
  String homeEmptyTitle(String city);

  /// No description provided for @homeEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'The city is calm with no registered reports. If you lost or found something, help others and create the first report!'**
  String get homeEmptySubtitle;

  /// No description provided for @homeEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Create first report'**
  String get homeEmptyAction;

  /// No description provided for @homeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to load reports'**
  String get homeErrorTitle;

  /// No description provided for @homeErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and pull to refresh or tap retry.'**
  String get homeErrorSubtitle;

  /// No description provided for @homeRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get homeRetryButton;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeChangeCity.
  ///
  /// In en, this message translates to:
  /// **'Change City'**
  String get homeChangeCity;

  /// No description provided for @homeSelectCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get homeSelectCityTitle;

  /// No description provided for @homeSelectCitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse found items in your governorate'**
  String get homeSelectCitySubtitle;

  /// No description provided for @homeSearchCityHint.
  ///
  /// In en, this message translates to:
  /// **'Search city or governorate...'**
  String get homeSearchCityHint;

  /// No description provided for @homeNoCitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No cities found matching your search'**
  String get homeNoCitiesFound;

  /// No description provided for @homeTrustBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified Community'**
  String get homeTrustBadge;

  /// No description provided for @homeTrustSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All found items are securely reported by the community in {city}'**
  String homeTrustSubtitle(String city);

  /// No description provided for @homeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String homeMinutesAgo(int count);

  /// No description provided for @homeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String homeHoursAgo(int count);

  /// No description provided for @homeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String homeDaysAgo(int count);

  /// No description provided for @homeFeedError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load home feed'**
  String get homeFeedError;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @activeReportsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active reports'**
  String activeReportsCount(int count);

  /// No description provided for @mostRecentFirst.
  ///
  /// In en, this message translates to:
  /// **'Most recent first'**
  String get mostRecentFirst;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @dateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get dateRangeLabel;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @dateFromValue.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String dateFromValue(String date);

  /// No description provided for @dateUntilValue.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String dateUntilValue(String date);

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @showResults.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get showResults;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching reports found.'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search filters.'**
  String get emptySearchMessage;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @searchFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reports'**
  String get searchFailedTitle;

  /// No description provided for @searchFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get searchFailedMessage;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Conversations and item matching'**
  String get messagesSubtitle;

  /// No description provided for @messagesSearchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search conversations...'**
  String get messagesSearchPlaceholder;

  /// No description provided for @messagesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get messagesEmptyTitle;

  /// No description provided for @messagesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'When a match is found for your lost or found items, you can chat here to arrange recovery safely.'**
  String get messagesEmptySubtitle;

  /// No description provided for @messagesPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get messagesPhotoLabel;

  /// No description provided for @messagesYouPrefix.
  ///
  /// In en, this message translates to:
  /// **'You: '**
  String get messagesYouPrefix;

  /// No description provided for @messagesYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get messagesYesterday;

  /// No description provided for @messagesNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get messagesNow;

  /// No description provided for @messagesRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get messagesRetry;

  /// No description provided for @messagesFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load messages'**
  String get messagesFailedTitle;

  /// No description provided for @messagesFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get messagesFailedSubtitle;

  /// No description provided for @messagesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get messagesFilterAll;

  /// No description provided for @messagesFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get messagesFilterUnread;

  /// No description provided for @messagesFilterLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get messagesFilterLost;

  /// No description provided for @messagesFilterFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get messagesFilterFound;

  /// No description provided for @messagesFilterVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get messagesFilterVerified;

  /// No description provided for @messagesExploreAction.
  ///
  /// In en, this message translates to:
  /// **'Explore Reports'**
  String get messagesExploreAction;

  /// No description provided for @messagesClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get messagesClearFilters;

  /// No description provided for @similarityScore.
  ///
  /// In en, this message translates to:
  /// **'{score}% Match'**
  String similarityScore(int score);

  /// No description provided for @viewMatch.
  ///
  /// In en, this message translates to:
  /// **'View match'**
  String get viewMatch;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @matchCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Match comparison'**
  String get matchCompareTitle;

  /// No description provided for @yourReport.
  ///
  /// In en, this message translates to:
  /// **'Your report'**
  String get yourReport;

  /// No description provided for @matchedReport.
  ///
  /// In en, this message translates to:
  /// **'Matched report'**
  String get matchedReport;

  /// No description provided for @compareCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get compareCategory;

  /// No description provided for @compareArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get compareArea;

  /// No description provided for @compareDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get compareDate;

  /// No description provided for @compareDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get compareDescription;

  /// No description provided for @hiddenDetailsNotice.
  ///
  /// In en, this message translates to:
  /// **'Private details are hidden to protect owner\'s privacy and ensure secure verification.'**
  String get hiddenDetailsNotice;

  /// No description provided for @startChat.
  ///
  /// In en, this message translates to:
  /// **'Start chat'**
  String get startChat;

  /// No description provided for @answerVerificationQuestions.
  ///
  /// In en, this message translates to:
  /// **'Answer verification questions'**
  String get answerVerificationQuestions;

  /// No description provided for @notMyItem.
  ///
  /// In en, this message translates to:
  /// **'Not my item'**
  String get notMyItem;

  /// No description provided for @noMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'No potential matches yet'**
  String get noMatchesTitle;

  /// No description provided for @noMatchesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll notify you automatically when a matching report is found.'**
  String get noMatchesSubtitle;

  /// No description provided for @potentialMatchesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Potential matches ({count})'**
  String potentialMatchesSectionTitle(int count);

  /// No description provided for @viewAllMatches.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAllMatches;

  /// No description provided for @matchDismissedMessage.
  ///
  /// In en, this message translates to:
  /// **'Match dismissed'**
  String get matchDismissedMessage;

  /// No description provided for @markAsRecovered.
  ///
  /// In en, this message translates to:
  /// **'Mark as Item Recovered'**
  String get markAsRecovered;

  /// No description provided for @confirmRecovery.
  ///
  /// In en, this message translates to:
  /// **'Confirm recovery'**
  String get confirmRecovery;

  /// No description provided for @confirmRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Item Recovered'**
  String get confirmRecoveryTitle;

  /// No description provided for @confirmRecoveryMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure this item has been safely recovered? This will close the report and notify the other party.'**
  String get confirmRecoveryMessage;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @handoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Handover instructions'**
  String get handoverTitle;

  /// No description provided for @handoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow these safety tips for a safe and smooth handover.'**
  String get handoverSubtitle;

  /// No description provided for @safetyTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety guidelines'**
  String get safetyTipsTitle;

  /// No description provided for @safetyTipPublic.
  ///
  /// In en, this message translates to:
  /// **'Meet in a well-lit, busy public location.'**
  String get safetyTipPublic;

  /// No description provided for @safetyTipDaylight.
  ///
  /// In en, this message translates to:
  /// **'Prefer meeting during daylight hours.'**
  String get safetyTipDaylight;

  /// No description provided for @safetyTipInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect the item carefully to verify ownership before leaving.'**
  String get safetyTipInspect;

  /// No description provided for @safetyTipCash.
  ///
  /// In en, this message translates to:
  /// **'Never exchange cash or transfer money.'**
  String get safetyTipCash;

  /// No description provided for @contactInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified contact details'**
  String get contactInfoTitle;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactPhone;

  /// No description provided for @contactEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmail;

  /// No description provided for @itemRecoveredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Item marked as recovered successfully!'**
  String get itemRecoveredSuccess;

  /// No description provided for @matchesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load matches. Please try again.'**
  String get matchesLoadError;

  /// No description provided for @matchesErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This match is no longer available'**
  String get matchesErrorNotFound;

  /// No description provided for @matchesErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do this action'**
  String get matchesErrorNotAllowed;

  /// No description provided for @matchesErrorInvalidState.
  ///
  /// In en, this message translates to:
  /// **'This match is already closed'**
  String get matchesErrorInvalidState;

  /// No description provided for @matchesErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection'**
  String get matchesErrorNetwork;

  /// No description provided for @matchDismissError.
  ///
  /// In en, this message translates to:
  /// **'Failed to dismiss match.'**
  String get matchDismissError;

  /// No description provided for @recoveryErrorNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Ownership is not verified yet.'**
  String get recoveryErrorNotVerified;

  /// No description provided for @recoveryErrorInvalidState.
  ///
  /// In en, this message translates to:
  /// **'This item or match is already closed.'**
  String get recoveryErrorInvalidState;

  /// No description provided for @recoveryErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized to perform this action.'**
  String get recoveryErrorNotAllowed;

  /// No description provided for @recoveryErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Failed to complete recovery. Please try again.'**
  String get recoveryErrorGeneric;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Matches, messages and recovery updates will appear here.'**
  String get notificationsEmptySubtitle;

  /// No description provided for @notificationsErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications'**
  String get notificationsErrorTitle;

  /// No description provided for @notificationsErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get notificationsErrorSubtitle;

  /// No description provided for @notificationsUntitledReport.
  ///
  /// In en, this message translates to:
  /// **'Untitled report'**
  String get notificationsUntitledReport;

  /// No description provided for @notificationsSomeone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get notificationsSomeone;

  /// No description provided for @notificationsItemLabel.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get notificationsItemLabel;

  /// No description provided for @notificationsPotentialMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Potential match found'**
  String get notificationsPotentialMatchTitle;

  /// No description provided for @notificationsPotentialMatchBody.
  ///
  /// In en, this message translates to:
  /// **'A {otherType} report may match your report \"{reportTitle}\" ({reportType}).'**
  String notificationsPotentialMatchBody(
    String otherType,
    String reportTitle,
    String reportType,
  );

  /// No description provided for @notificationsNewMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'New message from {actorName}'**
  String notificationsNewMessageTitle(String actorName);

  /// No description provided for @notificationsOwnershipVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Ownership verified'**
  String get notificationsOwnershipVerifiedTitle;

  /// No description provided for @notificationsOwnershipVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'{actorName} confirmed the item is yours. Arrange the handover.'**
  String notificationsOwnershipVerifiedBody(String actorName);

  /// No description provided for @notificationsMatchRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Match closed'**
  String get notificationsMatchRejectedTitle;

  /// No description provided for @notificationsMatchRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'{actorName} closed the match for \"{reportTitle}\".'**
  String notificationsMatchRejectedBody(String actorName, String reportTitle);

  /// No description provided for @notificationsItemRecoveredTitle.
  ///
  /// In en, this message translates to:
  /// **'Report recovered'**
  String get notificationsItemRecoveredTitle;

  /// No description provided for @notificationsItemRecoveredBody.
  ///
  /// In en, this message translates to:
  /// **'Your report \"{reportTitle}\" was marked Recovered.'**
  String notificationsItemRecoveredBody(String reportTitle);

  /// No description provided for @notificationsClaimPassedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification questions answered'**
  String get notificationsClaimPassedTitle;

  /// No description provided for @notificationsClaimPassedBody.
  ///
  /// In en, this message translates to:
  /// **'{actorName} answered the questions for \"{reportTitle}\" correctly. You can chat now.'**
  String notificationsClaimPassedBody(String actorName, String reportTitle);

  /// No description provided for @notificationsGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationsGenericTitle;

  /// No description provided for @notificationsGenericBody.
  ///
  /// In en, this message translates to:
  /// **'Open the app to see the details.'**
  String get notificationsGenericBody;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsUnread;

  /// No description provided for @notificationsMarkReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark the notification as read.'**
  String get notificationsMarkReadError;

  /// No description provided for @notificationsMarkAllReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark notifications as read.'**
  String get notificationsMarkAllReadError;

  /// No description provided for @chatSafetyBanner.
  ///
  /// In en, this message translates to:
  /// **'For your safety, meet in a public place and never transfer money or share banking details.'**
  String get chatSafetyBanner;

  /// No description provided for @chatConfirmOwnership.
  ///
  /// In en, this message translates to:
  /// **'Confirm Ownership'**
  String get chatConfirmOwnership;

  /// No description provided for @chatConfirmOwnershipSub.
  ///
  /// In en, this message translates to:
  /// **'Tap to verify this person is the rightful owner'**
  String get chatConfirmOwnershipSub;

  /// No description provided for @chatOwnershipVerified.
  ///
  /// In en, this message translates to:
  /// **'Ownership Verified'**
  String get chatOwnershipVerified;

  /// No description provided for @chatHandoverInstructions.
  ///
  /// In en, this message translates to:
  /// **'Handover Instructions'**
  String get chatHandoverInstructions;

  /// No description provided for @chatInputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chatInputPlaceholder;

  /// No description provided for @chatClosedMessage.
  ///
  /// In en, this message translates to:
  /// **'This conversation is closed'**
  String get chatClosedMessage;

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @chatFinderBadge.
  ///
  /// In en, this message translates to:
  /// **'Finder'**
  String get chatFinderBadge;

  /// No description provided for @chatOwnerBadge.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get chatOwnerBadge;

  /// No description provided for @chatOnline.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get chatOnline;

  /// No description provided for @chatConfirmDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Ownership Verification?'**
  String get chatConfirmDialogTitle;

  /// No description provided for @chatConfirmDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure this person has proven ownership of this item? This action will verify the match.'**
  String get chatConfirmDialogBody;

  /// No description provided for @chatConfirmSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ownership verified successfully!'**
  String get chatConfirmSuccess;

  /// No description provided for @chatPhotoPreview.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get chatPhotoPreview;

  /// No description provided for @chatPickImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not select image'**
  String get chatPickImageFailed;

  /// No description provided for @chatErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Conversation or item not found'**
  String get chatErrorNotFound;

  /// No description provided for @chatErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not authorized to perform this action'**
  String get chatErrorNotAllowed;

  /// No description provided for @chatErrorInvalidState.
  ///
  /// In en, this message translates to:
  /// **'Cannot perform this action in the current status'**
  String get chatErrorInvalidState;

  /// No description provided for @chatErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection'**
  String get chatErrorNetwork;

  /// No description provided for @chatErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again'**
  String get chatErrorUnknown;

  /// No description provided for @chatRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get chatRetry;

  /// No description provided for @chatSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message'**
  String get chatSendFailed;

  /// No description provided for @chatUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload photo'**
  String get chatUploadFailed;

  /// No description provided for @chatRejectMatch.
  ///
  /// In en, this message translates to:
  /// **'Reject Match'**
  String get chatRejectMatch;

  /// No description provided for @chatRejectConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Match?'**
  String get chatRejectConfirmTitle;

  /// No description provided for @chatRejectConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject this match? This conversation will be closed permanently.'**
  String get chatRejectConfirmBody;

  /// No description provided for @chatRejectConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get chatRejectConfirmAction;

  /// No description provided for @chatMatchRejectedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Match closed successfully'**
  String get chatMatchRejectedSuccess;

  /// No description provided for @chatWaitingForVerificationQuestions.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to answer your verification questions'**
  String chatWaitingForVerificationQuestions(String name);

  /// No description provided for @chatVerificationRequiredNotice.
  ///
  /// In en, this message translates to:
  /// **'You must answer the verification questions before opening this chat.'**
  String get chatVerificationRequiredNotice;

  /// No description provided for @chatVerifyOwnershipAction.
  ///
  /// In en, this message translates to:
  /// **'Answer Verification Questions'**
  String get chatVerifyOwnershipAction;

  /// No description provided for @reportDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Report details'**
  String get reportDetailsTitle;

  /// No description provided for @reportNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Report not found'**
  String get reportNotFoundTitle;

  /// No description provided for @reportNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This report does not exist or has been deleted.'**
  String get reportNotFoundMessage;

  /// No description provided for @reportDetailsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get reportDetailsCategory;

  /// No description provided for @reportDetailsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get reportDetailsLocation;

  /// No description provided for @reportDetailsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get reportDetailsDate;

  /// No description provided for @reportDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get reportDetailsDescription;

  /// No description provided for @reportDetailsPrivateDetails.
  ///
  /// In en, this message translates to:
  /// **'Private verification details'**
  String get reportDetailsPrivateDetails;

  /// No description provided for @privateDetailsHiddenNotice.
  ///
  /// In en, this message translates to:
  /// **'Private verification details are hidden to protect the owner.'**
  String get privateDetailsHiddenNotice;

  /// No description provided for @privateDetailsOwnerNotice.
  ///
  /// In en, this message translates to:
  /// **'Only you can see these verification details.'**
  String get privateDetailsOwnerNotice;

  /// No description provided for @questionsNotice.
  ///
  /// In en, this message translates to:
  /// **'This report requires answering ownership verification questions.'**
  String get questionsNotice;

  /// No description provided for @thisIsMine.
  ///
  /// In en, this message translates to:
  /// **'This is Mine'**
  String get thisIsMine;

  /// No description provided for @iFoundThis.
  ///
  /// In en, this message translates to:
  /// **'I Found This'**
  String get iFoundThis;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Open Chat'**
  String get openChat;

  /// No description provided for @claimBlocked.
  ///
  /// In en, this message translates to:
  /// **'You can\'t claim this item'**
  String get claimBlocked;

  /// No description provided for @claimFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit claim'**
  String get claimFailed;

  /// No description provided for @potentialMatchesForYou.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 potential match for you} other{{count} potential matches for you}}'**
  String potentialMatchesForYou(num count);

  /// No description provided for @privateDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Private verification details (optional)'**
  String get privateDetailsLabel;

  /// No description provided for @privateDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Details only the true owner would know (e.g. serial number, lock code, hidden marks)...'**
  String get privateDetailsHint;

  /// No description provided for @privateDetailsHelper.
  ///
  /// In en, this message translates to:
  /// **'Visible only to you. Used by the system to verify claims.'**
  String get privateDetailsHelper;

  /// No description provided for @fullscreenImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo {current} of {total}'**
  String fullscreenImageTitle(int current, int total);

  /// No description provided for @verificationQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ownership Verification Questions'**
  String get verificationQuestionsTitle;

  /// No description provided for @verificationQuestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add 1 to 3 multiple-choice questions. Anyone claiming this item must answer correctly before chatting.'**
  String get verificationQuestionsSubtitle;

  /// No description provided for @addQuestionButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add Question'**
  String get addQuestionButton;

  /// No description provided for @removeQuestionButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeQuestionButton;

  /// No description provided for @questionNumber.
  ///
  /// In en, this message translates to:
  /// **'Question {index}'**
  String questionNumber(int index);

  /// No description provided for @questionTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get questionTextLabel;

  /// No description provided for @questionTextHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. What color or brand is this item?'**
  String get questionTextHint;

  /// No description provided for @correctAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct Answer'**
  String get correctAnswerLabel;

  /// No description provided for @correctAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'The real answer (e.g. Black)'**
  String get correctAnswerHint;

  /// No description provided for @wrongChoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Wrong Choice {index}'**
  String wrongChoiceLabel(int index);

  /// No description provided for @wrongChoiceHint.
  ///
  /// In en, this message translates to:
  /// **'A believable wrong choice'**
  String get wrongChoiceHint;

  /// No description provided for @addWrongChoiceButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add Wrong Choice'**
  String get addWrongChoiceButton;

  /// No description provided for @questionRequiredError.
  ///
  /// In en, this message translates to:
  /// **'At least 1 verification question is required for found items.'**
  String get questionRequiredError;

  /// No description provided for @questionTooShortError.
  ///
  /// In en, this message translates to:
  /// **'Question must be at least 3 characters.'**
  String get questionTooShortError;

  /// No description provided for @answerRequiredError.
  ///
  /// In en, this message translates to:
  /// **'All answers are required.'**
  String get answerRequiredError;

  /// No description provided for @duplicateAnswersError.
  ///
  /// In en, this message translates to:
  /// **'All choices for a question must be unique.'**
  String get duplicateAnswersError;

  /// No description provided for @noPhotosAvailable.
  ///
  /// In en, this message translates to:
  /// **'No photos available'**
  String get noPhotosAvailable;

  /// No description provided for @claimVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Ownership'**
  String get claimVerifyTitle;

  /// No description provided for @claimVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answer the finder\'s questions to claim this item.'**
  String get claimVerifySubtitle;

  /// No description provided for @claimVerifyNotice.
  ///
  /// In en, this message translates to:
  /// **'You only have one chance. A wrong answer closes the match permanently.'**
  String get claimVerifyNotice;

  /// No description provided for @claimAnswerAllHint.
  ///
  /// In en, this message translates to:
  /// **'Answer every question to continue.'**
  String get claimAnswerAllHint;

  /// No description provided for @claimLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the questions'**
  String get claimLoadErrorTitle;

  /// No description provided for @claimLoadErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get claimLoadErrorSubtitle;

  /// No description provided for @claimSubmitError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t submit your answers. Please try again.'**
  String get claimSubmitError;

  /// No description provided for @claimSubmitAnswers.
  ///
  /// In en, this message translates to:
  /// **'Submit answers'**
  String get claimSubmitAnswers;

  /// No description provided for @claimConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'You only have one chance'**
  String get claimConfirmTitle;

  /// No description provided for @claimConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Once you submit, your answers can\'t be changed. If any answer is wrong, the match is closed and you can\'t claim this item again.'**
  String get claimConfirmBody;

  /// No description provided for @claimConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get claimConfirmAction;

  /// No description provided for @claimFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your answers didn\'t match. The match is closed and you can no longer claim this report.'**
  String get claimFailedMessage;

  /// No description provided for @claimBackToMatches.
  ///
  /// In en, this message translates to:
  /// **'Back to matches'**
  String get claimBackToMatches;

  /// No description provided for @claimUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to verify here'**
  String get claimUnavailableTitle;

  /// No description provided for @claimUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'This match doesn\'t need verification anymore. Open the match to see its current status.'**
  String get claimUnavailableMessage;

  /// No description provided for @claimOpenMatch.
  ///
  /// In en, this message translates to:
  /// **'Open match'**
  String get claimOpenMatch;

  /// No description provided for @errorViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorViewTitle;

  /// No description provided for @discardReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this report?'**
  String get discardReportTitle;

  /// No description provided for @discardReportMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get discardReportMessage;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @recoveryErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get recoveryErrorNetwork;

  /// No description provided for @profileGateTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get profileGateTitle;

  /// No description provided for @profileGateMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your account. Check your internet connection and try again.'**
  String get profileGateMessage;

  /// No description provided for @smartSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart search'**
  String get smartSearchTitle;

  /// No description provided for @smartSearchHeadline.
  ///
  /// In en, this message translates to:
  /// **'Describe what you lost or found'**
  String get smartSearchHeadline;

  /// No description provided for @smartSearchIntro.
  ///
  /// In en, this message translates to:
  /// **'Write it like you\'d tell a friend: where you were, when, and what it looks like.'**
  String get smartSearchIntro;

  /// No description provided for @smartSearchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. I was in Maadi and took the metro on Wednesday evening, and I lost a brown leather wallet...'**
  String get smartSearchHint;

  /// No description provided for @smartSearchAiNote.
  ///
  /// In en, this message translates to:
  /// **'Your text is analyzed by AI (Google Gemini). Money, names and numbers stay private.'**
  String get smartSearchAiNote;

  /// No description provided for @smartSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Search with AI'**
  String get smartSearchButton;

  /// No description provided for @smartSearchTooShort.
  ///
  /// In en, this message translates to:
  /// **'Write a little more so we can understand.'**
  String get smartSearchTooShort;

  /// No description provided for @smartSearchAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Reading your description...'**
  String get smartSearchAnalyzing;

  /// No description provided for @smartSearchFollowUpTitle.
  ///
  /// In en, this message translates to:
  /// **'One more question'**
  String get smartSearchFollowUpTitle;

  /// No description provided for @smartSearchAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get smartSearchAnswerHint;

  /// No description provided for @smartSearchAnswer.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get smartSearchAnswer;

  /// No description provided for @smartSearchSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get smartSearchSkip;

  /// No description provided for @smartSearchUnderstood.
  ///
  /// In en, this message translates to:
  /// **'What we understood'**
  String get smartSearchUnderstood;

  /// No description provided for @smartSearchShowingFound.
  ///
  /// In en, this message translates to:
  /// **'Searching found reports'**
  String get smartSearchShowingFound;

  /// No description provided for @smartSearchShowingLost.
  ///
  /// In en, this message translates to:
  /// **'Searching lost reports'**
  String get smartSearchShowingLost;

  /// No description provided for @smartSearchResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No matching reports} =1{1 matching report} other{{count} matching reports}}'**
  String smartSearchResults(int count);

  /// No description provided for @smartSearchNoResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches yet. Remove a filter, or report it so you get notified when it shows up.'**
  String get smartSearchNoResultsSubtitle;

  /// No description provided for @smartSearchReportLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Report it as lost'**
  String get smartSearchReportLostTitle;

  /// No description provided for @smartSearchReportFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Report it as found'**
  String get smartSearchReportFoundTitle;

  /// No description provided for @smartSearchReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll fill in the details from your description.'**
  String get smartSearchReportSubtitle;

  /// No description provided for @smartSearchRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 smart search left today} other{{count} smart searches left today}}'**
  String smartSearchRemaining(int count);

  /// No description provided for @smartSearchNewSearch.
  ///
  /// In en, this message translates to:
  /// **'New search'**
  String get smartSearchNewSearch;

  /// No description provided for @smartSearchDailyLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached'**
  String get smartSearchDailyLimitTitle;

  /// No description provided for @smartSearchDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You used today\'s smart searches. Try the normal search, or come back tomorrow.'**
  String get smartSearchDailyLimit;

  /// No description provided for @smartSearchAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Smart search is busy right now. Try again in a moment.'**
  String get smartSearchAiUnavailable;

  /// No description provided for @smartSearchSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please log in again.'**
  String get smartSearchSessionExpired;

  /// No description provided for @smartSearchUseNormalSearch.
  ///
  /// In en, this message translates to:
  /// **'Use normal search'**
  String get smartSearchUseNormalSearch;

  /// No description provided for @smartSearchEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the results. Try again.'**
  String get smartSearchEditFailed;

  /// No description provided for @smartSearchEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Describe what you lost'**
  String get smartSearchEntryTitle;

  /// No description provided for @smartSearchEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'In your own words, and let AI find it'**
  String get smartSearchEntrySubtitle;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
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
