// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'STJ MediLink';

  @override
  String get loginTitle => 'Login to your Account';

  @override
  String get signupTitle => 'Create your Account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get contactNumber => 'Contact Number';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get orSignInWith => '- Or sign in with -';

  @override
  String get orSignUpWith => '- Or sign up with -';

  @override
  String get noAccount => 'Don\'\'t have an account? ';

  @override
  String get signUpLink => 'Sign up';

  @override
  String get alreadyAccount => 'Already have an account? ';

  @override
  String get signInLink => 'Sign in';

  @override
  String get signInWithPhone => 'Sign in with Phone';

  @override
  String get enterOtp => 'Enter OTP';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get otpSent => 'OTP sent!';

  @override
  String get changeNumberResend => 'Change number / Resend OTP';

  @override
  String get welcome => 'Welcome!';

  @override
  String get patientDashboard => 'Patient Dashboard';

  @override
  String get welcomePatient => 'Welcome, Patient!';

  @override
  String get ambulanceDashboard => 'Ambulance Dashboard';

  @override
  String get welcomeDriver => 'Welcome, Driver!';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get welcomeAdmin => 'Welcome, Admin!';

  @override
  String get signOut => 'Sign out';

  @override
  String get createAccount => 'Create Account';

  @override
  String get ambulance => 'Ambulance';

  @override
  String get admins => 'Admins';

  @override
  String get patients => 'Patients';

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get newPassword => 'New Password (leave blank to keep)';

  @override
  String get role => 'Role';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get create => 'Create';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get accountUpdated => 'Account updated successfully';

  @override
  String get accountCreated => 'account created!';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get patient => 'Patient';

  @override
  String get sosButton => 'SOS';

  @override
  String get yourLocation => 'Your location';

  @override
  String get locating => 'Locating...';

  @override
  String requestAmbulance(String type) {
    return 'Request $type Ambulance';
  }

  @override
  String get confirmRequest => 'Confirm Request';

  @override
  String ambulanceType(String type) {
    return 'Type: $type Ambulance';
  }

  @override
  String price(String price) {
    return 'Price: $price';
  }

  @override
  String get dispatchMessage =>
      'An ambulance will be dispatched to your location.';

  @override
  String get confirm => 'Confirm';

  @override
  String helpOnWay(String type) {
    return '🚑 $type ambulance requested! Help is on the way.';
  }

  @override
  String get basicAmbulance => 'Basic';

  @override
  String get advancedAmbulance => 'Advanced';

  @override
  String get icuAmbulance => 'ICU';

  @override
  String get neonatalAmbulance => 'Neonatal';

  @override
  String get capacity2 => '2 patients';

  @override
  String get capacity1 => '1 patient';

  @override
  String get capacityInfant => '1 infant';
}
