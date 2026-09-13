import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @tourWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Kaam Down!'**
  String get tourWelcomeTitle;

  /// No description provided for @tourWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Would you like a quick tour to get started?'**
  String get tourWelcomeBody;

  /// No description provided for @tourBeginButton.
  ///
  /// In en, this message translates to:
  /// **'Begin Tour'**
  String get tourBeginButton;

  /// No description provided for @tourSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkipButton;

  /// No description provided for @helperTour1Title.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get helperTour1Title;

  /// No description provided for @helperTour1Body.
  ///
  /// In en, this message translates to:
  /// **'This screen is used to see what available jobs are there for your skill set.'**
  String get helperTour1Body;

  /// No description provided for @helperTour2Title.
  ///
  /// In en, this message translates to:
  /// **'Job Cards'**
  String get helperTour2Title;

  /// No description provided for @helperTour2Body.
  ///
  /// In en, this message translates to:
  /// **'The Job Overview is placed on the Cards. Tap on it to view more information or apply for it.'**
  String get helperTour2Body;

  /// No description provided for @helperTour3Title.
  ///
  /// In en, this message translates to:
  /// **'Available Now'**
  String get helperTour3Title;

  /// No description provided for @helperTour3Body.
  ///
  /// In en, this message translates to:
  /// **'You can set yourself Available for work so Hosts can find your Digital Card and send you job requests directly.'**
  String get helperTour3Body;

  /// No description provided for @helperTour4Title.
  ///
  /// In en, this message translates to:
  /// **'Pay Rates'**
  String get helperTour4Title;

  /// No description provided for @helperTour4Body.
  ///
  /// In en, this message translates to:
  /// **'After setting yourself Available, you can choose your expected pay rates for hosts to better understand pay requirements.'**
  String get helperTour4Body;

  /// No description provided for @helperTour5Title.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get helperTour5Title;

  /// No description provided for @helperTour5Body.
  ///
  /// In en, this message translates to:
  /// **'Access your Home Dashboard and Notifications here.'**
  String get helperTour5Body;

  /// No description provided for @helperTour6Title.
  ///
  /// In en, this message translates to:
  /// **'Invited/Applied'**
  String get helperTour6Title;

  /// No description provided for @helperTour6Body.
  ///
  /// In en, this message translates to:
  /// **'This is where you will find jobs you have applied to or have been requested to do.'**
  String get helperTour6Body;

  /// No description provided for @helperTour7Title.
  ///
  /// In en, this message translates to:
  /// **'Active Jobs'**
  String get helperTour7Title;

  /// No description provided for @helperTour7Body.
  ///
  /// In en, this message translates to:
  /// **'This is where the jobs you are currently doing is located. This section also holds the Hosts contact information.'**
  String get helperTour7Body;

  /// No description provided for @helperTour8Title.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get helperTour8Title;

  /// No description provided for @helperTour8Body.
  ///
  /// In en, this message translates to:
  /// **'You can edit your Information on this screen.'**
  String get helperTour8Body;

  /// No description provided for @helperTour9Title.
  ///
  /// In en, this message translates to:
  /// **'Switch Modes'**
  String get helperTour9Title;

  /// No description provided for @helperTour9Body.
  ///
  /// In en, this message translates to:
  /// **'If you need assistance, you can create a Host profile and create jobs or look for other workers.'**
  String get helperTour9Body;

  /// No description provided for @helperTour10Title.
  ///
  /// In en, this message translates to:
  /// **'Job Complete'**
  String get helperTour10Title;

  /// No description provided for @helperTour10Body.
  ///
  /// In en, this message translates to:
  /// **'To keep the quality of Helpers and Hosts please remember to close your Job by tapping \"Job Complete\" and submitting a review.'**
  String get helperTour10Body;

  /// No description provided for @hostTour1Title.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get hostTour1Title;

  /// No description provided for @hostTour1Body.
  ///
  /// In en, this message translates to:
  /// **'The Market will show workers who marked themselves available for work.'**
  String get hostTour1Body;

  /// No description provided for @hostTour2Title.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get hostTour2Title;

  /// No description provided for @hostTour2Body.
  ///
  /// In en, this message translates to:
  /// **'The filters that are currently available to choose from.'**
  String get hostTour2Body;

  /// No description provided for @hostTour3Title.
  ///
  /// In en, this message translates to:
  /// **'Helper Cards'**
  String get hostTour3Title;

  /// No description provided for @hostTour3Body.
  ///
  /// In en, this message translates to:
  /// **'Shows a preview of the Helper Profile, you can tap on their card to see their skillsets and send a job request directly.'**
  String get hostTour3Body;

  /// No description provided for @hostTour4Title.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get hostTour4Title;

  /// No description provided for @hostTour4Body.
  ///
  /// In en, this message translates to:
  /// **'Access your Home Dashboard and Notifications here.'**
  String get hostTour4Body;

  /// No description provided for @hostTour5Title.
  ///
  /// In en, this message translates to:
  /// **'Create Job'**
  String get hostTour5Title;

  /// No description provided for @hostTour5Body.
  ///
  /// In en, this message translates to:
  /// **'To create a new Job Requirement tap here to start the process.'**
  String get hostTour5Body;

  /// No description provided for @hostTour6Title.
  ///
  /// In en, this message translates to:
  /// **'Job Management'**
  String get hostTour6Title;

  /// No description provided for @hostTour6Body.
  ///
  /// In en, this message translates to:
  /// **'Open Posts and Active Jobs help you track your work.'**
  String get hostTour6Body;

  /// No description provided for @hostTour7Title.
  ///
  /// In en, this message translates to:
  /// **'Open Posts'**
  String get hostTour7Title;

  /// No description provided for @hostTour7Body.
  ///
  /// In en, this message translates to:
  /// **'Incomplete Job Posts will be saved on the Open Posts section until you delete it.'**
  String get hostTour7Body;

  /// No description provided for @hostTour8Title.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get hostTour8Title;

  /// No description provided for @hostTour8Body.
  ///
  /// In en, this message translates to:
  /// **'Manage your Host settings and information.'**
  String get hostTour8Body;

  /// No description provided for @hostTour9Title.
  ///
  /// In en, this message translates to:
  /// **'Switch Modes'**
  String get hostTour9Title;

  /// No description provided for @hostTour9Body.
  ///
  /// In en, this message translates to:
  /// **'If you are looking to provide a service, you can tap on it to create your Helper Profile.'**
  String get hostTour9Body;

  /// No description provided for @hostTour10Title.
  ///
  /// In en, this message translates to:
  /// **'Job Complete'**
  String get hostTour10Title;

  /// No description provided for @hostTour10Body.
  ///
  /// In en, this message translates to:
  /// **'Once the job is done, you can tap on it and select \"Job Complete\".'**
  String get hostTour10Body;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
