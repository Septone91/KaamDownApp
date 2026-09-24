// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get english => 'English';

  @override
  String get hindi => 'Hindi';

  @override
  String get bangla => 'Bangla';

  @override
  String get urdu => 'Urdu';

  @override
  String get tourWelcomeTitle => 'Welcome to Kaam Down!';

  @override
  String get tourWelcomeBody => 'Would you like a quick tour to get started?';

  @override
  String get tourBeginButton => 'Begin Tour';

  @override
  String get tourSkipButton => 'Skip';

  @override
  String get helperTour1Title => 'Market';

  @override
  String get helperTour1Body =>
      'This screen is used to see what available jobs are there for your skill set.';

  @override
  String get helperTour2Title => 'Job Cards';

  @override
  String get helperTour2Body =>
      'The Job Overview is placed on the Cards. Tap on it to view more information or apply for it.';

  @override
  String get helperTour3Title => 'Available Now';

  @override
  String get helperTour3Body =>
      'You can set yourself Available for work so Hosts can find your Digital Card and send you job requests directly.';

  @override
  String get helperTour4Title => 'Pay Rates';

  @override
  String get helperTour4Body =>
      'After setting yourself Available, you can choose your expected pay rates for hosts to better understand pay requirements.';

  @override
  String get helperTour5Title => 'Navigation';

  @override
  String get helperTour5Body =>
      'Access your Home Dashboard and Notifications here.';

  @override
  String get helperTour6Title => 'Invited/Applied';

  @override
  String get helperTour6Body =>
      'This is where you will find jobs you have applied to or have been requested to do.';

  @override
  String get helperTour7Title => 'Active Jobs';

  @override
  String get helperTour7Body =>
      'This is where the jobs you are currently doing is located. This section also holds the Hosts contact information.';

  @override
  String get helperTour8Title => 'Profile';

  @override
  String get helperTour8Body => 'You can edit your Information on this screen.';

  @override
  String get helperTour9Title => 'Switch Modes';

  @override
  String get helperTour9Body =>
      'If you need assistance, you can create a Host profile and create jobs or look for other workers.';

  @override
  String get helperTour10Title => 'Job Complete';

  @override
  String get helperTour10Body =>
      'To keep the quality of Helpers and Hosts please remember to close your Job by tapping \"Job Complete\" and submitting a review.';

  @override
  String get hostTour1Title => 'Market';

  @override
  String get hostTour1Body =>
      'The Market will show workers who marked themselves available for work.';

  @override
  String get hostTour2Title => 'Filters';

  @override
  String get hostTour2Body =>
      'The filters that are currently available to choose from.';

  @override
  String get hostTour3Title => 'Helper Cards';

  @override
  String get hostTour3Body =>
      'Shows a preview of the Helper Profile, you can tap on their card to see their skillsets and send a job request directly.';

  @override
  String get hostTour4Title => 'Navigation';

  @override
  String get hostTour4Body =>
      'Access your Home Dashboard and Notifications here.';

  @override
  String get hostTour5Title => 'Create Job';

  @override
  String get hostTour5Body =>
      'To create a new Job Requirement tap here to start the process.';

  @override
  String get hostTour6Title => 'Job Management';

  @override
  String get hostTour6Body =>
      'Open Posts and Active Jobs help you track your work.';

  @override
  String get hostTour7Title => 'Open Posts';

  @override
  String get hostTour7Body =>
      'Incomplete Job Posts will be saved on the Open Posts section until you delete it.';

  @override
  String get hostTour8Title => 'Profile';

  @override
  String get hostTour8Body => 'Manage your Host settings and information.';

  @override
  String get hostTour9Title => 'Switch Modes';

  @override
  String get hostTour9Body =>
      'If you are looking to provide a service, you can tap on it to create your Helper Profile.';

  @override
  String get hostTour10Title => 'Job Complete';

  @override
  String get hostTour10Body =>
      'Once the job is done, you can tap on it and select \"Job Complete\".';

  @override
  String get needTo => 'Need to\n';

  @override
  String get kaamDown => 'Kaam Down?';

  @override
  String get chooseProceed => 'Choose how you want to proceed.';

  @override
  String get signUpTitle => 'Sign-Up';

  @override
  String get signUpSubtitle => 'Create a new\naccount';

  @override
  String get loginTitle => 'Login';

  @override
  String get loginSubtitle => 'Access your\nexisting account';

  @override
  String get letsGetStarted => 'Let\'s get you started!';

  @override
  String get selectRoleToContinue => 'Select your role to continue.';

  @override
  String get host => 'Host';

  @override
  String get findHelpForTasks => 'Find help for tasks';

  @override
  String get helper => 'Helper';

  @override
  String get offerYourServices => 'Offer your services';

  @override
  String get back => 'Back';

  @override
  String get accountAlreadyExists => 'Account Already Exists';

  @override
  String get accountExistsLoginInstead =>
      'An account with this email address is already registered. Would you like to login instead?';

  @override
  String get errorDetails => 'Error Details:';

  @override
  String get ok => 'OK';

  @override
  String get loggingIn => 'Logging In...';

  @override
  String get registering => 'Registering...';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get createAccount => 'Create Account';

  @override
  String get logInToYourAccount => 'Log in to your account';

  @override
  String logInToYourRole(String role) {
    return 'Log in to your $role account';
  }

  @override
  String signUpAsRole(String role) {
    return 'Sign up as a $role';
  }

  @override
  String get email => 'Email';

  @override
  String get pleaseEnterYourEmail => 'Please enter your email';

  @override
  String get password => 'Password';

  @override
  String get passwordLengthError => 'Password must be at least 6 characters';

  @override
  String get logInButton => 'Log In';

  @override
  String get signUpButton => 'Sign Up';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithFacebook => 'Continue with Facebook';

  @override
  String get dontHaveAccount => 'Don\'t have an account? Sign Up';

  @override
  String get alreadyHaveAccount => 'Already have an account? Log In';
}
