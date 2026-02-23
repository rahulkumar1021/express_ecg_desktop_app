import 'app_localization.dart';

class AppEnglishLocalization extends AppLocalization {
  AppEnglishLocalization() : super(code: 'en', name: 'English');

  @override
  String get appName => 'English';

  @override
  String get noInternetConnection => 'No Internet Connection';

  @override
  String get cancelApiRequestError => 'Request to API server was cancelled';

  @override
  String get connectionTimeoutApiRequestError =>
      'Connection timeout with API server';

  @override
  String get invalidStatusApiRequestError => 'Received invalid status code %s';

  @override
  String get receiveTimeoutApiRequestError =>
      'Receive timeout in connection with API server';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get connectionError => 'Connection error';

  @override
  String get ecgServiceAtYourDoorStep => '24/7 ECG service at your doorstep';

  @override
  String get selectEcgDevice => 'Select ECG device';

  @override
  String get usbDevice => 'USB Device';

  @override
  String get bluetoothDevice => 'Bluetooth Device';

  @override
  String get phoneCamera => 'Phone Camera';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get login => 'Login';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get userNameEmptyToast => 'Username should not be blank';

  @override
  String get passwordEmptyToast => 'Password should not be blank';

  @override
  String get loginSuccessToast => 'Login successful';

  @override
  String get loginFailedToast => 'Entered Username or Password are incorrect';

  @override
  String get ok => 'OK';

  @override
  String get retry => 'Retry';

  @override
  String get exitConformation => 'Are you sure you want to exit?';

  @override
  String get selectDevice => 'Select Your Device';

  @override
  String get pleaseCheckYourNetworkConnection =>
      'Please check your network Connection.';

  @override
  String get sendTimeoutApiRequestError => 'Connection timeout with API server';

  @override
  String get expressECG => 'Express ECG';

  @override
  String get poweredBy => 'Powered by';

  @override
  String get registerYourPatientHere => 'Register your patient here...';

  @override
  String get captureECG => 'Capture ECG';

  @override
  String get reCaptureECG => 'Re-Capture ECG';

  @override
  String get patients => 'Patients';

  @override
  String get twentyFourHourSupport => '24/7 Support';

  @override
  String get feelFreeToContactOur => 'Feel free to contact our';

  @override
  String get supportTeamInNeed => 'support team in need';

  @override
  String get technicalSupport => 'Technical Support';

  @override
  String get customerSupport => 'Customer Support';

  @override
  String appVersion(String version) => 'version $version';

  @override
  String get no => 'No';

  @override
  String get yes => 'Yes';

  @override
  String get selectTitle => 'Select Title';

  @override
  String get firstName => 'First Name';

  @override
  String get middleName => 'Middle Name';

  @override
  String get more => 'More';

  //register screen

  @override
  String get addNewPatient => 'Add new patient';

  @override
  String get gender => 'Gender';

  @override
  String get mr => 'Mr.';

  @override
  String get ms => 'Ms.';

  @override
  String get mrs => 'Mrs.';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get submit => 'Submit';

  @override
  String get lastName => 'Last Name';

  @override
  String get dob => 'DOB';

  @override
  String get age => 'Age';

  @override
  String get address => 'Address';

  @override
  String get mobile => 'Mobile';

  @override
  String get firstNameEmptyToast => 'Please enter first name';

  @override
  String get lastNameEmptyToast => 'Please enter last name';

  @override
  String get invalidAgeToast => 'Please enter valid age';

  @override
  String get addressEmptyToast => 'Please enter address';

  @override
  String get titleEmptyToast => 'Please select title';

  @override
  String get genderEmptyToast => 'Please select gender';

  @override
  String get city => 'City';

  @override
  String get mobileNoEmptyToast => 'Please Enter Mobile No.';

  @override
  String get mobileNoValidToast => 'Please enter valid mobile No.';

  @override
  String get dobEmptyToast => 'Please Select Date of Birth';

  @override
  String get ageEmptyToast => 'Please Enter Age';

  @override
  String get emptyCityToast => 'Please enter city';

  @override
  String get patientRegisteredSuccessfully => 'Patient Registered Successfully';

  @override
  String get submitPatientDataSuccessFully => 'Submit patientData successFully';

  @override
  String get startDevice => 'Start Device';

  @override
  String get generateEcg => 'Generate ECG';

  @override
  String get pleaseConnectUsbDevice => 'Please connect USB device';

  @override
  String get stopDevice => 'Stop Device';

  @override
  String get measurements => 'Measurements';

  @override
  String get areYouSureYouWantRemovePatient =>
      'Are you sure you want to remove patient';

  @override
  String get a4LetterHead => 'A4 Letter Head';

  @override
  String get a4PlainPaper => 'A4 Plain Paper';

  @override
  String get thermalPaper => 'Thermal Paper';

  @override
  String get saveECG => 'Save';

  @override
  String get previewECG => 'Preview ECG';

  @override
  String get uploadingECGBottomSheetText =>
      'Please wait,\nECG is being generated';

  @override
  String get otherUsbDeviceConnectedMessage => 'USB Device Not Recognized';

  @override
  String get searchPatient => 'Search patient...';

  @override
  String get noSearchPatientFound => 'No Search patient found...';

  @override
  String get reportedPatient => 'Reported Patients';

  @override
  String get quickAndEasyPatientRegistration =>
      'Quick and easy patient registration';

  @override
  String get captureAndAnalyzeData => 'Capture and analyze ECG data';

  @override
  String get viewPatientReports => 'View patient reports';

  @override
  String get testYourDevice => 'Test Your Device';

  @override
  String get connecting => 'Connecting...';

  @override
  String get disconnectDevice => 'Disconnect Device';

  @override
  String get connectDevice => 'Connect To Device';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get search => 'search';

  @override
  String get invalidDobToast => 'Select valid DOB';

  @override
  String get registeredPatient => 'Registered Patients';

  @override
  String get noPatientDataFound => 'No patient data found';

  @override
  String get pleaseConnectDevice => 'Please connect the ECG Device';

  @override
  String get ecgGraph => 'ECG Graph';

  @override
  String get hr => 'HR (bpm)';

  @override
  String get rr => 'R-R (ms)';

  @override
  String get pr => 'PR (ms)';

  @override
  String get qrs => 'QRs (ms)';

  @override
  String get st => 'ST (ms)';

  @override
  String get qtc => 'QTc (ms)';

  @override
  String get qt => 'QT (ms)';

  @override
  String get t => 'T (deg)';

  @override
  String get p => 'P (deg)';

  @override
  String get qrsDeg => 'QRS (deg)';

  @override
  String get cancel => 'Cancel';

  @override
  String get ecgSavedSuccessfully => 'ECG Saved Successfully';

  @override
  String get reportedOn => 'Reported on: ';

  @override
  String get vitalEase => 'Vital Ease';

  @override
  String get reportDownloadedInDownloadsFolder =>
      'Report Downloaded in Downloads Folder';

  @override
  String get download => 'Download';

  @override
  String get generatingECG => 'Generating ECG...';

  @override
  String get print => 'Print';

  @override
  String get signUp => 'Sign Up';

  @override
  String get signUpScreen => 'Sign Up Screen';

  @override
  String get signUpSuccessToast => 'Sign up successful!';

  @override
  String get userAlreadyExistsToast => 'User already exists with this Username';

  @override
  String get somethingWentWrongToast =>
      'Something went wrong. Please try again.';

  @override
  String get invalidCredentialsToast =>
      'Invalid Username or password. Please try again.';

  @override
  String get areYouSureYouWantToLogOut => 'Are you sure you want to logout?';

  @override
  String get diastolic => 'Diastolic';

  @override
  String get systolic => 'Systolic';

  @override
  String get spo2 => 'Spo2';

  @override
  String get backConformation => 'Are you sure you want to go back?';

  @override
  String get userLimitReachedToast =>
      'User limit reached. Delete a user first.';

  @override
  String get userDeletedSuccessToast => 'User deleted successfully.';

  @override
  String get adminPasswordIncorrect => 'Incorrect admin password';

  @override
  String get adminPasswordChangeSuccess =>
      'Admin password changed successfully.';

  @override
  String get adminCurrentPasswordIncorrect => 'Current password is incorrect.';

  @override
  String get passwordUpdateSuccess => 'Password updated successfully.';

  @override
  String get passwordUpdateFail => 'Failed to update password.';

  @override
  String get userDeleteSuccess => 'User deleted successfully.';

  @override
  String get adminAccountCreateSuccess => 'Admin account created successfully!';

  @override
  String get adminAlreadyExist => 'Admin already exists.';

  @override
  String get adminAccess => 'Admin Access';

  @override
  String get adminPortal => 'Admin Portal';

  @override
  String get enterAdminPassword => 'Enter Admin Password';

  @override
  String get passwordEncrypted =>
      'Your password is encrypted and never visible.';

  @override
  String get adminPassword => 'Admin Password';

  @override
  String get verify => 'Verify';

  @override
  String get admin => 'Admin';

  @override
  String get changeAdminPassword => 'Change Admin Password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get enterCurrentPassword => 'Enter your current password';

  @override
  String get currentPasswordIncorrect => 'Current password is incorrect';

  @override
  String get verifyCurrentPassword => 'Verify Current Password';

  @override
  String get update => 'Update';

  @override
  String get passwordNotMatch => 'Passwords do not match';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get enterPassword => 'Enter a Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get deleteUser => 'Delete user';

  @override
  String get changePassword => 'Change password';

  @override
  String get createNewUser => 'Create New User';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get userManagement => 'User Management';

  @override
  String get deleteUserConfirmTitle => 'Delete User';

  @override
  String deleteUserConfirmMessage(String email) =>
      'Are you sure you want to delete "$email"?\nThis cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get enterNewPassword => 'Enter new password';

  @override
  String get minSixCharacters => 'Min 6 characters';

  @override
  String get newPasswordMustDiffer => 'New password must differ from current';

  @override
  String changePasswordForUser(String email) =>
      'Change Password for\n"$email"';

  @override
  String get noUsersYet =>
      'No users yet.\nTap "Create New User" to add one.';

  @override
  String userLimitReachedBanner(int max) =>
      'User limit reached ($max/$max). Delete a user before creating a new one.';

  @override
  String get firstTimeSetup => 'First Time Setup';

  @override
  String get createAdminAccountToGetStarted =>
      'Create your admin account to get started.';

  @override
  String get createAdminAccount => 'Create Admin Account';

  @override
  String get adminUsername => 'Admin Username';

  @override
  String get createAdmin => 'Create Admin';

  // ── Admin Auth ───────────────────────────────────────────────

  @override
  String get enterSecretKey => 'Please enter the support key';

  @override
  String get invalidSupportKey =>
      'Invalid key. Please contact your support team.';

  @override
  String get enterNewPasswordError => 'Please enter a new password';

  @override
  String get passwordMinSixChars => 'Password must be at least 6 characters';

  @override
  String get passwordResetSuccess =>
      'Password reset successfully. Please log in with your new password.';

  @override
  String get forgotAdminPassword => 'Forgot Admin Password?';

  @override
  String get forgotAdminPasswordDescription =>
      'Admin passwords can only be reset by the technical support team.'
          '\nContact them and ask them to verify their identity using the support key.';

  @override
  String get contactTechnicalSupport =>
      'Contact Technical Support - 6359693059 / 6359693030';

  @override
  String get verifySupportKey => 'Verify Support Key';

  @override
  String get verifySupportKeyDialogDescription =>
      'The technical support team must enter the Support key configured for this application.';

  @override
  String get anyDeskSecretKey => 'Support Key';

  @override
  String get secretKeyNeverDisplayed =>
      'This key is never displayed — only your support team knows it.';

  @override
  String get verifyKey => 'Verify Support Key';

  @override
  String get identityVerified => 'Identity Verified';

  @override
  String get identityVerifiedDescription =>
      'Support key matched. You can now set a new admin password.';

  @override
  String get resetPassword => 'Reset Password';
}