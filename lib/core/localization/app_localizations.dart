import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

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
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @bankAccounts.
  ///
  /// In en, this message translates to:
  /// **'Bank accounts'**
  String get bankAccounts;

  /// No description provided for @nomineeDetails.
  ///
  /// In en, this message translates to:
  /// **'Nominee details'**
  String get nomineeDetails;

  /// No description provided for @kycDocuments.
  ///
  /// In en, this message translates to:
  /// **'KYC & documents'**
  String get kycDocuments;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get helpSupport;

  /// No description provided for @termsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Terms & privacy'**
  String get termsPrivacy;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @walletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get walletBalance;

  /// No description provided for @viewWallet.
  ///
  /// In en, this message translates to:
  /// **'View wallet'**
  String get viewWallet;

  /// No description provided for @activeTrades.
  ///
  /// In en, this message translates to:
  /// **'Active Trades'**
  String get activeTrades;

  /// No description provided for @completedTrades.
  ///
  /// In en, this message translates to:
  /// **'Completed Trades'**
  String get completedTrades;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since'**
  String get memberSince;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @searchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Search language'**
  String get searchLanguage;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @underDevelopment.
  ///
  /// In en, this message translates to:
  /// **'This feature will be available in the next release.'**
  String get underDevelopment;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get myOrders;

  /// No description provided for @languageHelperText.
  ///
  /// In en, this message translates to:
  /// **'App menus, buttons and notifications will switch to the selected language. Farmer partner and execution agency updates remain in the language they were originally posted in.'**
  String get languageHelperText;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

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

  /// No description provided for @navMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get navMarket;

  /// No description provided for @navContracts.
  ///
  /// In en, this message translates to:
  /// **'Contracts'**
  String get navContracts;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @exploreTabTrades.
  ///
  /// In en, this message translates to:
  /// **'Trades'**
  String get exploreTabTrades;

  /// No description provided for @exploreTabFarmerPartners.
  ///
  /// In en, this message translates to:
  /// **'Farmer partners'**
  String get exploreTabFarmerPartners;

  /// No description provided for @exploreTabFpcs.
  ///
  /// In en, this message translates to:
  /// **'FPCs'**
  String get exploreTabFpcs;

  /// No description provided for @searchTradesCategories.
  ///
  /// In en, this message translates to:
  /// **'Search trades, categories'**
  String get searchTradesCategories;

  /// No description provided for @noTradesFound.
  ///
  /// In en, this message translates to:
  /// **'No trades found'**
  String get noTradesFound;

  /// No description provided for @noFarmerPartnersFound.
  ///
  /// In en, this message translates to:
  /// **'No farmer partners found'**
  String get noFarmerPartnersFound;

  /// No description provided for @noFpcPartnersFound.
  ///
  /// In en, this message translates to:
  /// **'No FPC partners found'**
  String get noFpcPartnersFound;

  /// No description provided for @pullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh or check back later'**
  String get pullToRefresh;

  /// No description provided for @locationAny.
  ///
  /// In en, this message translates to:
  /// **'Location: Any'**
  String get locationAny;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Sort: Newest'**
  String get sortNewest;

  /// No description provided for @ratingAny.
  ///
  /// In en, this message translates to:
  /// **'Rating: Any'**
  String get ratingAny;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @marketplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplaceTitle;

  /// No description provided for @searchFreshProduce.
  ///
  /// In en, this message translates to:
  /// **'Search fresh produce'**
  String get searchFreshProduce;

  /// No description provided for @myContracts.
  ///
  /// In en, this message translates to:
  /// **'My contracts'**
  String get myContracts;

  /// No description provided for @noContractsInTab.
  ///
  /// In en, this message translates to:
  /// **'No contracts found in this tab.'**
  String get noContractsInTab;

  /// No description provided for @inputAdvance.
  ///
  /// In en, this message translates to:
  /// **'INPUT ADVANCE'**
  String get inputAdvance;

  /// No description provided for @marketPriceRef.
  ///
  /// In en, this message translates to:
  /// **'MARKET PRICE (REF.)'**
  String get marketPriceRef;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @loggedInAs.
  ///
  /// In en, this message translates to:
  /// **'Logged in as'**
  String get loggedInAs;

  /// No description provided for @activeBatch.
  ///
  /// In en, this message translates to:
  /// **'Active batch'**
  String get activeBatch;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @avgRating.
  ///
  /// In en, this message translates to:
  /// **'Avg rating'**
  String get avgRating;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @noActiveBatchesAssigned.
  ///
  /// In en, this message translates to:
  /// **'No Active Batches Assigned'**
  String get noActiveBatchesAssigned;

  /// No description provided for @noActiveBatchesDesc.
  ///
  /// In en, this message translates to:
  /// **'You currently don\'t have any active batches assigned to your farm. Once an FPC assigns a lot to you, it will appear right here.'**
  String get noActiveBatchesDesc;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get enterPhoneNumber;

  /// No description provided for @enterPhoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to receive one-time verification code'**
  String get enterPhoneDesc;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @byContinu.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our Terms of'**
  String get byContinu;

  /// No description provided for @servicePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Service and Privacy Policy.'**
  String get servicePrivacyPolicy;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a 6-digit verification code to +91 '**
  String get otpSentTo;

  /// No description provided for @didntReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get didntReceiveCode;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @resendOtpIn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in '**
  String get resendOtpIn;

  /// No description provided for @verifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyContinue;

  /// No description provided for @secureVerification.
  ///
  /// In en, this message translates to:
  /// **'SECURE VERIFICATION PORTAL'**
  String get secureVerification;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @debugDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Debug Diagnostics'**
  String get debugDiagnostics;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @active0.
  ///
  /// In en, this message translates to:
  /// **'Active (0)'**
  String get active0;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;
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
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
