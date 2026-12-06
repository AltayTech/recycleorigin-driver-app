import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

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
    Locale('ar'),
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'RecycleOrigin Driver'**
  String get appTitle;

  /// No description provided for @homeTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTabLabel;

  /// No description provided for @requestTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestTabLabel;

  /// No description provided for @shopTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTabLabel;

  /// No description provided for @profileTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTabLabel;

  /// No description provided for @exitDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit application'**
  String get exitDialogTitle;

  /// No description provided for @exitDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to exit the application?'**
  String get exitDialogMessage;

  /// No description provided for @noLabel.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noLabel;

  /// No description provided for @yesLabel.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesLabel;

  /// No description provided for @appBarTitle.
  ///
  /// In en, this message translates to:
  /// **'RecycleOrigin'**
  String get appBarTitle;

  /// No description provided for @statisticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsLabel;

  /// No description provided for @guideLabel.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get guideLabel;

  /// No description provided for @contactUsLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactUsLabel;

  /// No description provided for @aboutUsLabel.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get aboutUsLabel;

  /// No description provided for @supportTicketsLabel.
  ///
  /// In en, this message translates to:
  /// **'Support tickets'**
  String get supportTicketsLabel;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get logoutConfirmMessage;

  /// No description provided for @navigationErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Navigation error: '**
  String get navigationErrorPrefix;

  /// No description provided for @signOutErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error signing out: '**
  String get signOutErrorPrefix;

  /// No description provided for @logoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutLabel;

  /// No description provided for @loginLabel.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLabel;

  /// No description provided for @userProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get userProfileLabel;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @loginSuccessSnack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginSuccessSnack;

  /// No description provided for @logoutSuccessSnack.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been signed out'**
  String get logoutSuccessSnack;

  /// No description provided for @confirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmLabel;

  /// No description provided for @goToProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Please complete your profile information first.'**
  String get goToProfileDescription;

  /// No description provided for @dearUserTitle.
  ///
  /// In en, this message translates to:
  /// **'Dear user'**
  String get dearUserTitle;

  /// No description provided for @logoutSuccessDescription.
  ///
  /// In en, this message translates to:
  /// **'You have successfully logged out.'**
  String get logoutSuccessDescription;

  /// No description provided for @warehouseDeliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Warehouse delivery'**
  String get warehouseDeliveryLabel;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @warehouseComingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'Warehouse delivery is coming soon. Collection, wallet, and your route are available now.'**
  String get warehouseComingSoonMessage;

  /// No description provided for @collectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collectionLabel;

  /// No description provided for @walletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get walletLabel;

  /// No description provided for @notLoggedInLabel.
  ///
  /// In en, this message translates to:
  /// **'You are not logged in.'**
  String get notLoggedInLabel;

  /// No description provided for @loginToAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Login to your account'**
  String get loginToAccountLabel;

  /// No description provided for @userProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'User profile'**
  String get userProfileTitle;

  /// No description provided for @personalInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInfoLabel;

  /// No description provided for @wasteManagementSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'Waste management system'**
  String get wasteManagementSystemTitle;

  /// No description provided for @loginErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Login error'**
  String get loginErrorTitle;

  /// No description provided for @connectionFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection failed.'**
  String get connectionFailedMessage;

  /// No description provided for @connectionRetryMessage.
  ///
  /// In en, this message translates to:
  /// **'Connection failed, please try again.'**
  String get connectionRetryMessage;

  /// No description provided for @okLabel.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get okLabel;

  /// No description provided for @enterReceivedCodeMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the received code.'**
  String get enterReceivedCodeMessage;

  /// No description provided for @enterPhoneToLoginMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to log in.'**
  String get enterPhoneToLoginMessage;

  /// No description provided for @enterPhoneValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a phone number.'**
  String get enterPhoneValidationMessage;

  /// No description provided for @getVerificationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Get verification code'**
  String get getVerificationCodeLabel;

  /// No description provided for @correctPhoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit phone number'**
  String get correctPhoneNumberLabel;

  /// No description provided for @splashTitle.
  ///
  /// In en, this message translates to:
  /// **'RecycleOrigin\nDriver app.'**
  String get splashTitle;

  /// No description provided for @splashVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Trial version 1.0'**
  String get splashVersionLabel;

  /// No description provided for @aboutStoreLabel.
  ///
  /// In en, this message translates to:
  /// **'About store'**
  String get aboutStoreLabel;

  /// No description provided for @returnPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Return policy'**
  String get returnPolicyLabel;

  /// No description provided for @privacyPolicyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyLabel;

  /// No description provided for @howToOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'How to order'**
  String get howToOrderLabel;

  /// No description provided for @guideHowToUseLabel.
  ///
  /// In en, this message translates to:
  /// **'Using the app'**
  String get guideHowToUseLabel;

  /// No description provided for @guideHowItWorksTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get guideHowItWorksTitle;

  /// No description provided for @guidePoliciesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Policies & FAQ'**
  String get guidePoliciesSectionTitle;

  /// No description provided for @guideLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not load help content. Check your connection and try again.'**
  String get guideLoadErrorMessage;

  /// No description provided for @guideStepCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection requests'**
  String get guideStepCollectionTitle;

  /// No description provided for @guideStepCollectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and complete assigned pickups from the Collection tab.'**
  String get guideStepCollectionSubtitle;

  /// No description provided for @guideStepRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s route'**
  String get guideStepRouteTitle;

  /// No description provided for @guideStepRouteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow optimized stops and mark arrivals and completions.'**
  String get guideStepRouteSubtitle;

  /// No description provided for @guideStepWarehouseTitle.
  ///
  /// In en, this message translates to:
  /// **'Warehouse delivery'**
  String get guideStepWarehouseTitle;

  /// No description provided for @guideStepWarehouseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deliver collected waste to the warehouse from the Warehouse tab.'**
  String get guideStepWarehouseSubtitle;

  /// No description provided for @guideStepWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet & earnings'**
  String get guideStepWalletTitle;

  /// No description provided for @guideStepWalletSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track balance and transaction history in Wallet.'**
  String get guideStepWalletSubtitle;

  /// No description provided for @guideStepPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get guideStepPerformanceTitle;

  /// No description provided for @guideStepPerformanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View stats, goals, and achievements on the Performance tab.'**
  String get guideStepPerformanceSubtitle;

  /// No description provided for @guideStepSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get guideStepSupportTitle;

  /// No description provided for @guideStepSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open a ticket when you need help from the team.'**
  String get guideStepSupportSubtitle;

  /// No description provided for @faqLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faqLabel;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get paymentMethodLabel;

  /// No description provided for @loginPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Login page'**
  String get loginPageLabel;

  /// No description provided for @profilePageLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile page'**
  String get profilePageLabel;

  /// No description provided for @loginRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'You must log in to continue.'**
  String get loginRequiredDescription;

  /// No description provided for @completeProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Please complete your profile information to continue.'**
  String get completeProfileDescription;

  /// No description provided for @requestSubmittedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your request has been submitted successfully.'**
  String get requestSubmittedSuccess;

  /// No description provided for @requestDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get requestDetailTitle;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @weightKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightKgLabel;

  /// No description provided for @priceTomanLabel.
  ///
  /// In en, this message translates to:
  /// **'Price (Toman)'**
  String get priceTomanLabel;

  /// No description provided for @noWasteToDeliver.
  ///
  /// In en, this message translates to:
  /// **'No waste to deliver.'**
  String get noWasteToDeliver;

  /// No description provided for @alreadyCollected.
  ///
  /// In en, this message translates to:
  /// **'Already collected!'**
  String get alreadyCollected;

  /// No description provided for @gotItLabel.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotItLabel;

  /// No description provided for @deliverLabel.
  ///
  /// In en, this message translates to:
  /// **'Deliver'**
  String get deliverLabel;

  /// No description provided for @deliverToWarehouseLabel.
  ///
  /// In en, this message translates to:
  /// **'Deliver to warehouse'**
  String get deliverToWarehouseLabel;

  /// No description provided for @countLabel.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get countLabel;

  /// No description provided for @countWithColon.
  ///
  /// In en, this message translates to:
  /// **'Count:'**
  String get countWithColon;

  /// No description provided for @ofLabel.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get ofLabel;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @noProductAvailable.
  ///
  /// In en, this message translates to:
  /// **'No product available.'**
  String get noProductAvailable;

  /// No description provided for @noRequestAvailable.
  ///
  /// In en, this message translates to:
  /// **'No request available.'**
  String get noRequestAvailable;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @customerWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer weight'**
  String get customerWeightLabel;

  /// No description provided for @deliveryWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery weight'**
  String get deliveryWeightLabel;

  /// No description provided for @noWasteAdded.
  ///
  /// In en, this message translates to:
  /// **'No waste added.'**
  String get noWasteAdded;

  /// No description provided for @noAccessLabel.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get noAccessLabel;

  /// No description provided for @noneLabel.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneLabel;

  /// No description provided for @settlementRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Payout request'**
  String get settlementRequestTitle;

  /// No description provided for @payoutStaffHandledHint.
  ///
  /// In en, this message translates to:
  /// **'This submits a payout request for staff to process. It is not an instant bank transfer.'**
  String get payoutStaffHandledHint;

  /// No description provided for @pointsLabel.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get pointsLabel;

  /// No description provided for @tomanLabel.
  ///
  /// In en, this message translates to:
  /// **'Toman'**
  String get tomanLabel;

  /// No description provided for @shebaNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Sheba number'**
  String get shebaNumberLabel;

  /// No description provided for @requestedAmountToman.
  ///
  /// In en, this message translates to:
  /// **'Requested amount (Toman)'**
  String get requestedAmountToman;

  /// No description provided for @requestListTitle.
  ///
  /// In en, this message translates to:
  /// **'Request list'**
  String get requestListTitle;

  /// No description provided for @enterShebaNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter your Sheba number.'**
  String get enterShebaNumber;

  /// No description provided for @submitRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get submitRequestLabel;

  /// No description provided for @transactionListTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction list'**
  String get transactionListTitle;

  /// No description provided for @forLabel.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get forLabel;

  /// No description provided for @amountTomanLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (Toman)'**
  String get amountTomanLabel;

  /// No description provided for @settlementRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'Settlement request'**
  String get settlementRequestLabel;

  /// No description provided for @noTransactionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No transaction available.'**
  String get noTransactionAvailable;

  /// No description provided for @newAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'New address'**
  String get newAddressLabel;

  /// No description provided for @addressNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Address name'**
  String get addressNameLabel;

  /// No description provided for @areasLabel.
  ///
  /// In en, this message translates to:
  /// **'Areas:'**
  String get areasLabel;

  /// No description provided for @selectAreaMessage.
  ///
  /// In en, this message translates to:
  /// **'Please select the desired area.'**
  String get selectAreaMessage;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @noAreaSelected.
  ///
  /// In en, this message translates to:
  /// **'No area selected!'**
  String get noAreaSelected;

  /// No description provided for @personInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Person information'**
  String get personInfoTitle;

  /// No description provided for @specificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Specifications'**
  String get specificationsLabel;

  /// No description provided for @firstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastNameLabel;

  /// No description provided for @userTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'User type'**
  String get userTypeLabel;

  /// No description provided for @userTypeColon.
  ///
  /// In en, this message translates to:
  /// **'User type:'**
  String get userTypeColon;

  /// No description provided for @provinceLabel.
  ///
  /// In en, this message translates to:
  /// **'Province'**
  String get provinceLabel;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @postalCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get postalCodeLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordHint;

  /// No description provided for @invalidCredentialsMessage.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please try again.'**
  String get invalidCredentialsMessage;

  /// No description provided for @enterEmailValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email.'**
  String get enterEmailValidationMessage;

  /// No description provided for @enterPasswordValidationMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get enterPasswordValidationMessage;

  /// No description provided for @authWelcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBackTitle;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEmailInvalid;

  /// No description provided for @authOpenMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get authOpenMenuTooltip;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @vehicleTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle type'**
  String get vehicleTypeLabel;

  /// No description provided for @vehicleColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle color'**
  String get vehicleColorLabel;

  /// No description provided for @plateNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get plateNumberLabel;

  /// No description provided for @infoEditedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Information has been updated.'**
  String get infoEditedSuccess;

  /// No description provided for @editProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileLabel;

  /// No description provided for @profileSaveFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not save profile. Please try again.'**
  String get profileSaveFailedMessage;

  /// No description provided for @profileNameRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter your first and last name.'**
  String get profileNameRequiredMessage;

  /// No description provided for @profileTypesListEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'The type list could not be loaded. You can still save; your current account type is used.'**
  String get profileTypesListEmptyHint;

  /// No description provided for @selectWarehouseLabel.
  ///
  /// In en, this message translates to:
  /// **'Select warehouse'**
  String get selectWarehouseLabel;

  /// No description provided for @selectWarehouseMessage.
  ///
  /// In en, this message translates to:
  /// **'Please select the desired warehouse.'**
  String get selectWarehouseMessage;

  /// No description provided for @kilogramLabel.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kilogramLabel;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortMostExpensive.
  ///
  /// In en, this message translates to:
  /// **'Most expensive'**
  String get sortMostExpensive;

  /// No description provided for @sortCheapest.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get sortCheapest;

  /// No description provided for @collectRequestStatusPendingAssignment.
  ///
  /// In en, this message translates to:
  /// **'Pending driver assignment'**
  String get collectRequestStatusPendingAssignment;

  /// No description provided for @collectRequestStatusPendingDriverAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Pending driver acceptance'**
  String get collectRequestStatusPendingDriverAcceptance;

  /// No description provided for @collectRequestStatusDriverAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted by driver'**
  String get collectRequestStatusDriverAccepted;

  /// No description provided for @collectRequestStatusCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collectRequestStatusCollected;

  /// No description provided for @collectRequestStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get collectRequestStatusCancelled;

  /// No description provided for @collectRequestStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get collectRequestStatusInProgress;

  /// No description provided for @collectAcceptLabel.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get collectAcceptLabel;

  /// No description provided for @collectRejectLabel.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get collectRejectLabel;

  /// No description provided for @collectAcceptedSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Request accepted. You can continue with this pickup.'**
  String get collectAcceptedSuccessMessage;

  /// No description provided for @collectAcceptedStateHint.
  ///
  /// In en, this message translates to:
  /// **'You have accepted this request. Update weights below when you collect.'**
  String get collectAcceptedStateHint;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @applicationLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Application language'**
  String get applicationLanguageLabel;

  /// No description provided for @englishLabel.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLabel;

  /// No description provided for @turkishLabel.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get turkishLabel;

  /// No description provided for @arabicLabel.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabicLabel;

  /// No description provided for @settingsScreenIntro.
  ///
  /// In en, this message translates to:
  /// **'Preferences apply immediately and are saved on this device.'**
  String get settingsScreenIntro;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how the app looks on this device.'**
  String get appearanceSectionDescription;

  /// No description provided for @themeModeSystemLabel.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeModeSystemLabel;

  /// No description provided for @themeModeLightLabel.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLightLabel;

  /// No description provided for @themeModeDarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDarkLabel;

  /// No description provided for @appInformationSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'App information'**
  String get appInformationSectionTitle;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @collectTotalWeightColon.
  ///
  /// In en, this message translates to:
  /// **'Total weight:'**
  String get collectTotalWeightColon;

  /// No description provided for @collectPerKgColon.
  ///
  /// In en, this message translates to:
  /// **'Per kg:'**
  String get collectPerKgColon;

  /// No description provided for @collectTotalPriceColon.
  ///
  /// In en, this message translates to:
  /// **'Total price:'**
  String get collectTotalPriceColon;

  /// No description provided for @fieldRequiredValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a value.'**
  String get fieldRequiredValidation;

  /// No description provided for @transactionOperationWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get transactionOperationWithdrawal;

  /// No description provided for @transactionOperationDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get transactionOperationDeposit;

  /// No description provided for @collectRequestStatusPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get collectRequestStatusPickedUp;

  /// No description provided for @confirmPickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Pickup'**
  String get confirmPickupLabel;

  /// No description provided for @confirmPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Pickup'**
  String get confirmPickupTitle;

  /// No description provided for @confirmPickupMessage.
  ///
  /// In en, this message translates to:
  /// **'You are about to confirm that you have picked up all the waste items. Please verify the exact weights before confirming.'**
  String get confirmPickupMessage;

  /// No description provided for @confirmPickupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Pickup confirmed successfully.'**
  String get confirmPickupSuccess;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @wasteItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Waste Items'**
  String get wasteItemsLabel;

  /// No description provided for @customerEstimateLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer estimate'**
  String get customerEstimateLabel;

  /// No description provided for @exactWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Exact weight (kg)'**
  String get exactWeightLabel;

  /// No description provided for @pickupSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup Summary'**
  String get pickupSummaryLabel;

  /// No description provided for @totalItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total items'**
  String get totalItemsLabel;

  /// No description provided for @totalEstimatedWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated weight'**
  String get totalEstimatedWeightLabel;

  /// No description provided for @totalExactWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Exact weight'**
  String get totalExactWeightLabel;

  /// No description provided for @requestInfoLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Info'**
  String get requestInfoLabel;

  /// No description provided for @scheduledTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Scheduled time'**
  String get scheduledTimeLabel;

  /// No description provided for @driverActionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get driverActionsLabel;

  /// No description provided for @requestPickedUpHint.
  ///
  /// In en, this message translates to:
  /// **'This request has been picked up. Waiting for admin approval.'**
  String get requestPickedUpHint;

  /// No description provided for @myRequestsLabel.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequestsLabel;

  /// No description provided for @collectListSortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get collectListSortTooltip;

  /// No description provided for @collectListFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get collectListFilterTooltip;

  /// No description provided for @collectListSortSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort requests'**
  String get collectListSortSheetTitle;

  /// No description provided for @collectListFilterSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by status'**
  String get collectListFilterSheetTitle;

  /// No description provided for @collectListSortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get collectListSortNewestFirst;

  /// No description provided for @collectListSortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get collectListSortOldestFirst;

  /// No description provided for @collectListSortIdDesc.
  ///
  /// In en, this message translates to:
  /// **'Request ID (high to low)'**
  String get collectListSortIdDesc;

  /// No description provided for @collectListSortIdAsc.
  ///
  /// In en, this message translates to:
  /// **'Request ID (low to high)'**
  String get collectListSortIdAsc;

  /// No description provided for @collectListFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get collectListFilterAll;

  /// No description provided for @collectListFilterNeedsAction.
  ///
  /// In en, this message translates to:
  /// **'Needs your action'**
  String get collectListFilterNeedsAction;

  /// No description provided for @collectListDateAll.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get collectListDateAll;

  /// No description provided for @collectListDateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get collectListDateToday;

  /// No description provided for @collectListDateThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get collectListDateThisWeek;

  /// No description provided for @collectListDateThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get collectListDateThisMonth;

  /// No description provided for @collectListDateCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get collectListDateCustom;

  /// No description provided for @collectListDateSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Select date range'**
  String get collectListDateSheetTitle;

  /// No description provided for @collectListDateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String collectListDateRangeLabel(String start, String end);

  /// No description provided for @pickupLocationMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get pickupLocationMapTitle;

  /// No description provided for @openInMapsAppLabel.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMapsAppLabel;

  /// No description provided for @openMapsAppFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open a maps app.'**
  String get openMapsAppFailed;

  /// No description provided for @pickupMapPreviewSemantics.
  ///
  /// In en, this message translates to:
  /// **'Pickup location map. Tap to open in your maps app.'**
  String get pickupMapPreviewSemantics;

  /// No description provided for @gpsCoordinatesLabel.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get gpsCoordinatesLabel;

  /// No description provided for @pickupLocationMarkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupLocationMarkerTitle;

  /// No description provided for @mapScreenMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get mapScreenMyLocation;

  /// No description provided for @openStreetMapAttributionShort.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap'**
  String get openStreetMapAttributionShort;

  /// No description provided for @driverSessionDateCaption.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get driverSessionDateCaption;

  /// No description provided for @driverSessionTimeCaption.
  ///
  /// In en, this message translates to:
  /// **'Device time'**
  String get driverSessionTimeCaption;

  /// No description provided for @driverSessionHeaderSemantic.
  ///
  /// In en, this message translates to:
  /// **'Date {date}, device time {time}'**
  String driverSessionHeaderSemantic(String date, String time);

  /// No description provided for @customerAverageRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer average rating'**
  String get customerAverageRatingLabel;

  /// No description provided for @rateCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate this customer'**
  String get rateCustomerTitle;

  /// No description provided for @rateCustomerHint.
  ///
  /// In en, this message translates to:
  /// **'How was this pickup experience with the customer?'**
  String get rateCustomerHint;

  /// No description provided for @ratingCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get ratingCommentLabel;

  /// No description provided for @submitRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get submitRatingLabel;

  /// No description provided for @yourRatingSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback'**
  String get yourRatingSubmitted;

  /// No description provided for @ratingsSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get ratingsSectionLabel;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authOrDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOrDivider;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address linked to your account and we\'ll send you instructions to reset your password.'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authForgotPasswordSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authForgotPasswordSendButton;

  /// No description provided for @authForgotPasswordSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get authForgotPasswordSentTitle;

  /// No description provided for @authForgotPasswordSentBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent password-reset instructions to {email}. Follow the link in the email to choose a new password.'**
  String authForgotPasswordSentBody(String email);

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToLogin;

  /// No description provided for @authVerifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyEmailTitle;

  /// No description provided for @authVerifyEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a verification link to {email}. Please open the link to activate your account.'**
  String authVerifyEmailSubtitle(String email);

  /// No description provided for @authVerifyEmailIveVerified.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get authVerifyEmailIveVerified;

  /// No description provided for @authVerifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get authVerifyEmailResend;

  /// No description provided for @authVerifyEmailResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String authVerifyEmailResendIn(int seconds);

  /// No description provided for @authVerifyEmailNotYet.
  ///
  /// In en, this message translates to:
  /// **'Your email is still not verified. Please check your inbox.'**
  String get authVerifyEmailNotYet;

  /// No description provided for @authVerifyEmailResentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Verification email resent.'**
  String get authVerifyEmailResentSuccess;

  /// No description provided for @authVerifyEmailLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authVerifyEmailLogout;

  /// No description provided for @authGoogleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get authGoogleSignInFailed;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get authNetworkError;

  /// No description provided for @authGenericError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the request. Please try again.'**
  String get authGenericError;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get authEmailRequired;

  /// No description provided for @authEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authEmailAlreadyRegistered;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authRegisterButton;

  /// No description provided for @authFirstNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your first name'**
  String get authFirstNameRequired;

  /// No description provided for @authLastNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your last name'**
  String get authLastNameRequired;

  /// No description provided for @authNotRegisteredPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get authNotRegisteredPrompt;

  /// No description provided for @authSwitchToLoginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authSwitchToLoginPrompt;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateAccountTitle;

  /// No description provided for @authSubtitleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your driver account.'**
  String get authSubtitleSignIn;

  /// No description provided for @authSubtitleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create an account to start delivering.'**
  String get authSubtitleSignUp;

  /// No description provided for @driverRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get driverRoleLabel;

  /// No description provided for @myVehicleLabel.
  ///
  /// In en, this message translates to:
  /// **'My vehicle'**
  String get myVehicleLabel;

  /// No description provided for @myRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'My route'**
  String get myRouteLabel;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @accountSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSectionTitle;

  /// No description provided for @activitySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activitySectionTitle;

  /// No description provided for @preferencesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSectionTitle;

  /// No description provided for @supportSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportSectionTitle;

  /// No description provided for @walletBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get walletBalanceLabel;

  /// No description provided for @ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get ratingLabel;

  /// No description provided for @noRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'No rating yet'**
  String get noRatingLabel;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersionLabel(String version);

  /// No description provided for @vehicleSummaryLabel.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} · {color} · {plate}'**
  String vehicleSummaryLabel(String vehicle, String color, String plate);

  /// No description provided for @storesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Stores'**
  String get storesCountLabel;

  /// No description provided for @profileLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Check your connection and try again.'**
  String get profileLoadErrorMessage;

  /// No description provided for @profileCopyrightLabel.
  ///
  /// In en, this message translates to:
  /// **'© {year} {appName}'**
  String profileCopyrightLabel(String year, String appName);

  /// No description provided for @inboxPreferencesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox & preferences'**
  String get inboxPreferencesSectionTitle;

  /// No description provided for @basicInfoSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic information'**
  String get basicInfoSectionTitle;

  /// No description provided for @contactSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactSectionTitle;

  /// No description provided for @addressSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressSectionTitle;

  /// No description provided for @vehicleSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details'**
  String get vehicleSectionTitle;

  /// No description provided for @saveLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveLabel;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobileLabel;

  /// No description provided for @copyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLabel;

  /// No description provided for @copiedToClipboardMessage.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboardMessage;

  /// No description provided for @personalInfoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View and update your account details below.'**
  String get personalInfoSubtitle;

  /// No description provided for @phoneIsLoginIdentifierHint.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number is used to sign in and cannot be changed here.'**
  String get phoneIsLoginIdentifierHint;

  /// No description provided for @emailIsLoginCredentialHint.
  ///
  /// In en, this message translates to:
  /// **'Your email address is used to sign in and cannot be changed here.'**
  String get emailIsLoginCredentialHint;

  /// No description provided for @userTypeReadOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Your account type is assigned by your administrator and cannot be changed here.'**
  String get userTypeReadOnlyHint;

  /// No description provided for @postalCodeHintMessage.
  ///
  /// In en, this message translates to:
  /// **'Postal code is usually 5 digits.'**
  String get postalCodeHintMessage;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Discard them and leave?'**
  String get discardChangesMessage;

  /// No description provided for @discardLabel.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardLabel;

  /// No description provided for @keepEditingLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditingLabel;

  /// No description provided for @vehicleContactSupportHint.
  ///
  /// In en, this message translates to:
  /// **'Vehicle details are managed by your administrator. Contact support if something looks incorrect.'**
  String get vehicleContactSupportHint;

  /// No description provided for @notificationsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSectionTitle;

  /// No description provided for @notificationsSectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how you receive route updates and promotional messages.'**
  String get notificationsSectionDescription;

  /// No description provided for @notificationCategoryTransactional.
  ///
  /// In en, this message translates to:
  /// **'Route & account updates'**
  String get notificationCategoryTransactional;

  /// No description provided for @notificationCategoryMarketing.
  ///
  /// In en, this message translates to:
  /// **'News & promotions'**
  String get notificationCategoryMarketing;

  /// No description provided for @notificationChannelPush.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get notificationChannelPush;

  /// No description provided for @notificationChannelInApp.
  ///
  /// In en, this message translates to:
  /// **'In-app inbox'**
  String get notificationChannelInApp;

  /// No description provided for @notificationPrefsSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences saved'**
  String get notificationPrefsSavedMessage;

  /// No description provided for @notificationPrefsLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not load notification settings.'**
  String get notificationPrefsLoadErrorMessage;

  /// No description provided for @notificationPrefsSavingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get notificationPrefsSavingLabel;

  /// No description provided for @performanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performanceTitle;

  /// No description provided for @performanceHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your performance'**
  String get performanceHeroTitle;

  /// No description provided for @performancePickupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get performancePickupsLabel;

  /// No description provided for @performanceWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight hauled'**
  String get performanceWeightLabel;

  /// No description provided for @performanceEarningsLabel.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get performanceEarningsLabel;

  /// No description provided for @performanceXpLabel.
  ///
  /// In en, this message translates to:
  /// **'{current} XP · {toNext} to next'**
  String performanceXpLabel(int current, int toNext);

  /// No description provided for @performanceStreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get performanceStreakTitle;

  /// No description provided for @performanceStreakValue.
  ///
  /// In en, this message translates to:
  /// **'{current} wk · best {longest}'**
  String performanceStreakValue(int current, int longest);

  /// No description provided for @performanceGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly goal'**
  String get performanceGoalTitle;

  /// No description provided for @performanceTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup trend'**
  String get performanceTrendTitle;

  /// No description provided for @performanceBadgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get performanceBadgesTitle;

  /// No description provided for @performanceLeaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get performanceLeaderboardTitle;

  /// No description provided for @performanceRankSummary.
  ///
  /// In en, this message translates to:
  /// **'Rank #{position} of {total} · top {percentile}%'**
  String performanceRankSummary(int position, int total, double percentile);

  /// No description provided for @performanceRange7d.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get performanceRange7d;

  /// No description provided for @performanceRange30d.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get performanceRange30d;

  /// No description provided for @performanceRange90d.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get performanceRange90d;

  /// No description provided for @performanceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load performance data.'**
  String get performanceLoadError;

  /// No description provided for @routeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'My route'**
  String get routeTodayTitle;

  /// No description provided for @routeRebuildTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rebuild route from assigned collects'**
  String get routeRebuildTooltip;

  /// No description provided for @routeLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load route'**
  String get routeLoadErrorTitle;

  /// No description provided for @routeUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get routeUnknownError;

  /// No description provided for @routeBuildingTitle.
  ///
  /// In en, this message translates to:
  /// **'Building your route…'**
  String get routeBuildingTitle;

  /// No description provided for @routeBuildingBody.
  ///
  /// In en, this message translates to:
  /// **'Finding the best order for today\'s pickups. This takes a few seconds.'**
  String get routeBuildingBody;

  /// No description provided for @routeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No route yet'**
  String get routeEmptyTitle;

  /// No description provided for @routeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Assign collection requests to your driver account, then enable routing in the admin panel.'**
  String get routeEmptyBody;

  /// No description provided for @refreshLabel.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshLabel;

  /// No description provided for @routeRebuildDevButton.
  ///
  /// In en, this message translates to:
  /// **'Rebuild route (dev)'**
  String get routeRebuildDevButton;

  /// No description provided for @routeStopsProgress.
  ///
  /// In en, this message translates to:
  /// **'{total} stops · {completed} done'**
  String routeStopsProgress(int total, int completed);

  /// No description provided for @routeStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop #{sequence}'**
  String routeStopTitle(int sequence);

  /// No description provided for @routeStopEta.
  ///
  /// In en, this message translates to:
  /// **'ETA: {time}'**
  String routeStopEta(String time);

  /// No description provided for @routeNavigateButton.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get routeNavigateButton;

  /// No description provided for @routeArrivedButton.
  ///
  /// In en, this message translates to:
  /// **'I\'ve arrived'**
  String get routeArrivedButton;

  /// No description provided for @routeCompletedButton.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get routeCompletedButton;

  /// No description provided for @routeFailedButton.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete'**
  String get routeFailedButton;

  /// No description provided for @routeConfirmCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this stop complete?'**
  String get routeConfirmCompleteTitle;

  /// No description provided for @routeConfirmCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Dispatch will see this stop as done. Confirm pickup weights on the Collection tab if you have not already.'**
  String get routeConfirmCompleteMessage;

  /// No description provided for @routeConfirmFailTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete this stop?'**
  String get routeConfirmFailTitle;

  /// No description provided for @routeConfirmFailMessage.
  ///
  /// In en, this message translates to:
  /// **'Dispatch will see this stop as unsuccessful. You can add a short reason.'**
  String get routeConfirmFailMessage;

  /// No description provided for @routeFailReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get routeFailReasonLabel;

  /// No description provided for @routeConfirmSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip this stop?'**
  String get routeConfirmSkipTitle;

  /// No description provided for @routeConfirmSkipMessage.
  ///
  /// In en, this message translates to:
  /// **'It stays on your list as skipped. You can add it back later today.'**
  String get routeConfirmSkipMessage;

  /// No description provided for @routeCustomerLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get routeCustomerLabel;

  /// No description provided for @routeScheduleLabel.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get routeScheduleLabel;

  /// No description provided for @routeDemandLabel.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get routeDemandLabel;

  /// No description provided for @routeWeightKg.
  ///
  /// In en, this message translates to:
  /// **'{weight} kg'**
  String routeWeightKg(String weight);

  /// No description provided for @routeNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No planned arrival time'**
  String get routeNoSchedule;

  /// No description provided for @routeCallCustomer.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get routeCallCustomer;

  /// No description provided for @routeCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start a phone call.'**
  String get routeCallFailed;

  /// No description provided for @routeStopDoneBanner.
  ///
  /// In en, this message translates to:
  /// **'This stop is complete.'**
  String get routeStopDoneBanner;

  /// No description provided for @routeStopFailedBanner.
  ///
  /// In en, this message translates to:
  /// **'This stop was marked unsuccessful.'**
  String get routeStopFailedBanner;

  /// No description provided for @routeStopSkippedBanner.
  ///
  /// In en, this message translates to:
  /// **'This stop is skipped. Add it back if you will visit it today.'**
  String get routeStopSkippedBanner;

  /// No description provided for @routeCompleteHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Mark complete to enter the weights and confirm the pickup.'**
  String get routeCompleteHint;

  /// No description provided for @routeItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get routeItemsLabel;

  /// No description provided for @routeLocationPermissionBanner.
  ///
  /// In en, this message translates to:
  /// **'Precise location is needed so dispatch can see you on route, including when the app is not in use. A notification stays on while sharing.'**
  String get routeLocationPermissionBanner;

  /// No description provided for @routeLocationPermissionAction.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get routeLocationPermissionAction;

  /// No description provided for @routeLocationSharingBanner.
  ///
  /// In en, this message translates to:
  /// **'Your precise location is being shared with dispatch, including when the app is not in use. A persistent notification stays on until this route is finished.'**
  String get routeLocationSharingBanner;

  /// No description provided for @locationDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Location sharing'**
  String get locationDisclosureTitle;

  /// No description provided for @locationDisclosureBody.
  ///
  /// In en, this message translates to:
  /// **'RecycleOrigin Driver collects precise location data to enable live sharing of your vehicle with dispatch while you complete today\'s pickups, even when the app is not in use (for example while you navigate or the phone is in your pocket). Sharing starts only after you open My route with remaining stops. A persistent notification stays on while sharing is active. Sharing stops when the route is finished or you sign out. Location is also used in the app to center the map and sort stops by distance. Location is not used for ads.'**
  String get locationDisclosureBody;

  /// No description provided for @locationDisclosureContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get locationDisclosureContinue;

  /// No description provided for @locationDisclosureNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get locationDisclosureNotNow;

  /// No description provided for @locationHelpSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationHelpSectionTitle;

  /// No description provided for @routeLocationNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'On route — location sharing'**
  String get routeLocationNotificationTitle;

  /// No description provided for @routeLocationNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Dispatch can see your location while you complete today\'s pickups.'**
  String get routeLocationNotificationText;

  /// No description provided for @routeLocationNotificationChannel.
  ///
  /// In en, this message translates to:
  /// **'On-route location sharing'**
  String get routeLocationNotificationChannel;

  /// No description provided for @routeSkipStopLabel.
  ///
  /// In en, this message translates to:
  /// **'Skip stop'**
  String get routeSkipStopLabel;

  /// No description provided for @routeIncludeStopLabel.
  ///
  /// In en, this message translates to:
  /// **'Include in route'**
  String get routeIncludeStopLabel;

  /// No description provided for @routeStopStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get routeStopStatusPending;

  /// No description provided for @routeStopStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get routeStopStatusArrived;

  /// No description provided for @routeStopStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get routeStopStatusCompleted;

  /// No description provided for @routeStopStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get routeStopStatusFailed;

  /// No description provided for @routeStopStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get routeStopStatusSkipped;

  /// No description provided for @routeListSortSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort stops'**
  String get routeListSortSheetTitle;

  /// No description provided for @routeListSortSequence.
  ///
  /// In en, this message translates to:
  /// **'Route order'**
  String get routeListSortSequence;

  /// No description provided for @routeListSortEta.
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get routeListSortEta;

  /// No description provided for @routeListSortWeight.
  ///
  /// In en, this message translates to:
  /// **'Estimated weight'**
  String get routeListSortWeight;

  /// No description provided for @routeListSortDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance from me'**
  String get routeListSortDistance;

  /// No description provided for @routeListDistanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not read your location. Showing route order.'**
  String get routeListDistanceUnavailable;

  /// No description provided for @routeListFilterSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter stops'**
  String get routeListFilterSheetTitle;

  /// No description provided for @routeListFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All stops'**
  String get routeListFilterAll;

  /// No description provided for @routeListFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Filtered'**
  String get routeListFilterActive;

  /// No description provided for @routeListFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stops match this filter.'**
  String get routeListFilterEmpty;

  /// No description provided for @routeMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Route map'**
  String get routeMapTitle;

  /// No description provided for @routeMapZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get routeMapZoomIn;

  /// No description provided for @routeMapZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get routeMapZoomOut;

  /// No description provided for @routeMapFitRoute.
  ///
  /// In en, this message translates to:
  /// **'Show whole route'**
  String get routeMapFitRoute;

  /// No description provided for @routeMapDepotLabel.
  ///
  /// In en, this message translates to:
  /// **'Depot'**
  String get routeMapDepotLabel;

  /// No description provided for @routeMapLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not read your location.'**
  String get routeMapLocationUnavailable;

  /// No description provided for @routeNavigateSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Navigate to stop #{sequence}'**
  String routeNavigateSheetTitle(int sequence);

  /// No description provided for @routeNavigateRemember.
  ///
  /// In en, this message translates to:
  /// **'Always use this app'**
  String get routeNavigateRemember;

  /// No description provided for @routeNavigateOpeningIn.
  ///
  /// In en, this message translates to:
  /// **'Opening {app}…'**
  String routeNavigateOpeningIn(String app);

  /// No description provided for @routeNavigateChangeApp.
  ///
  /// In en, this message translates to:
  /// **'Change app'**
  String get routeNavigateChangeApp;

  /// No description provided for @routeNavigateFullRoute.
  ///
  /// In en, this message translates to:
  /// **'Full route in Google Maps'**
  String get routeNavigateFullRoute;

  /// No description provided for @routeNavigateFullRouteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Next {count} stops as waypoints'**
  String routeNavigateFullRouteSubtitle(int count);

  /// No description provided for @routeNavigateAppleMaps.
  ///
  /// In en, this message translates to:
  /// **'Apple Maps'**
  String get routeNavigateAppleMaps;

  /// No description provided for @routeNavigateDeviceMaps.
  ///
  /// In en, this message translates to:
  /// **'Maps app'**
  String get routeNavigateDeviceMaps;

  /// No description provided for @routeNavigateBrowser.
  ///
  /// In en, this message translates to:
  /// **'Google Maps (browser)'**
  String get routeNavigateBrowser;

  /// No description provided for @routeNavigateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open a navigation app.'**
  String get routeNavigateFailed;

  /// No description provided for @routeNextStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Next stop'**
  String get routeNextStopTitle;

  /// No description provided for @routeNavigateToNextStop.
  ///
  /// In en, this message translates to:
  /// **'Navigate to next stop'**
  String get routeNavigateToNextStop;

  /// No description provided for @routeAllStopsDone.
  ///
  /// In en, this message translates to:
  /// **'All stops are done for today.'**
  String get routeAllStopsDone;

  /// No description provided for @routeRemainingSummary.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {distance} · {duration}'**
  String routeRemainingSummary(String distance, String duration);

  /// No description provided for @routeLegSummary.
  ///
  /// In en, this message translates to:
  /// **'{distance} · {duration} drive'**
  String routeLegSummary(String distance, String duration);

  /// No description provided for @routeDistanceKm.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String routeDistanceKm(String value);

  /// No description provided for @routeDistanceM.
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String routeDistanceM(int value);

  /// No description provided for @routeDurationMin.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String routeDurationMin(int minutes);

  /// No description provided for @routeDurationHourMin.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String routeDurationHourMin(int hours, int minutes);

  /// No description provided for @routeReoptimizeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Re-optimize from my location'**
  String get routeReoptimizeTooltip;

  /// No description provided for @routeReoptimizeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-optimize remaining stops?'**
  String get routeReoptimizeConfirmTitle;

  /// No description provided for @routeReoptimizeConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The order of your open stops will be recalculated from where you are now. Completed, failed and skipped stops stay as they are.'**
  String get routeReoptimizeConfirmMessage;

  /// No description provided for @routeReoptimizeAction.
  ///
  /// In en, this message translates to:
  /// **'Re-optimize'**
  String get routeReoptimizeAction;

  /// No description provided for @routeReoptimizeDone.
  ///
  /// In en, this message translates to:
  /// **'Route updated from your location.'**
  String get routeReoptimizeDone;

  /// No description provided for @routeUnassignedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not in optimized plan'**
  String get routeUnassignedTitle;

  /// No description provided for @routeUnassignedBody.
  ///
  /// In en, this message translates to:
  /// **'These stops did not fit today\'s plan (time window, load, road access or the daily stop limit). Visit them if you can.'**
  String get routeUnassignedBody;

  /// No description provided for @routeFallbackOrderBanner.
  ///
  /// In en, this message translates to:
  /// **'Route optimizer is offline — stops are ordered by time slot and distance.'**
  String get routeFallbackOrderBanner;

  /// No description provided for @routeMapStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Route start'**
  String get routeMapStartLabel;

  /// No description provided for @routeMapFollowMe.
  ///
  /// In en, this message translates to:
  /// **'Follow my location'**
  String get routeMapFollowMe;

  /// No description provided for @routeStopDetailsButton.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get routeStopDetailsButton;

  /// No description provided for @routeArrivalPrompt.
  ///
  /// In en, this message translates to:
  /// **'You\'re near stop #{sequence}. Mark as arrived?'**
  String routeArrivalPrompt(int sequence);

  /// No description provided for @routeTimeWindow.
  ///
  /// In en, this message translates to:
  /// **'Pickup window: {start}–{end}'**
  String routeTimeWindow(String start, String end);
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
      <String>['ar', 'en', 'tr'].contains(locale.languageCode);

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
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
