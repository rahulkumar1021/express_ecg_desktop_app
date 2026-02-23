import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/localization_imports.dart';

abstract class AppLocalization extends BaseLocalization {
  AppLocalization({
    required super.code,
    required super.name,
    super.country,
  });

  static AppLocalization currentLocalization() =>
      Localization.currentLocalization as AppLocalization;

  String get appName;

  String get pleaseCheckYourNetworkConnection;

  String get sendTimeoutApiRequestError;

  //Login
  String get ecgServiceAtYourDoorStep;

  String get selectEcgDevice;

  String get usbDevice;

  String get bluetoothDevice;

  String get phoneCamera;

  String get rememberMe;

  String get forgotPassword;

  String get login;

  String get password;

  String get username;

  String get userNameEmptyToast;

  String get passwordEmptyToast;

  String get loginSuccessToast;

  String get loginFailedToast;

  String get selectDevice;

  String get ok;

  String get signUpScreen;

  String get signUp;

  String get retry;

  String get exitConformation;

  String get expressECG;

  String get poweredBy;

  String get registerYourPatientHere;

  String get captureECG;

  String get patients;

  String get twentyFourHourSupport;

  String get feelFreeToContactOur;

  String get supportTeamInNeed;

  String get technicalSupport;

  String get customerSupport;

  String appVersion(String version);

  String get yes;

  String get no;

  String get selectTitle;

  String get firstName;

  String get middleName;

  String get lastName;

  String get dob;

  String get age;

  String get gender;

  String get address;

  String get mobile;

  String get addressEmptyToast;

  String get titleEmptyToast;

  String get genderEmptyToast;

  String get search;

  String get submit;

  String get submitPatientDataSuccessFully;

  String get startDevice;

  String get generateEcg;

  String get pleaseConnectUsbDevice;

  String get stopDevice;

  String get measurements;

  String get reCaptureECG;

  String get areYouSureYouWantRemovePatient;

  String get a4LetterHead;

  String get a4PlainPaper;

  String get thermalPaper;

  String get saveECG;

  String get previewECG;

  String get uploadingECGBottomSheetText;

  String get otherUsbDeviceConnectedMessage;

  String get firstNameEmptyToast;

  String get lastNameEmptyToast;

  String get mobileNoEmptyToast;

  String get mobileNoValidToast;

  String get dobEmptyToast;

  String get ageEmptyToast;

  String get invalidAgeToast;

  String get emptyCityToast;

  String get mr;

  String get ms;

  String get mrs;

  String get male;

  String get female;

  String get addNewPatient;

  String get city;

  String get searchPatient;

  String get noSearchPatientFound;

  String get reportedPatient;

  String get quickAndEasyPatientRegistration;

  String get captureAndAnalyzeData;

  String get viewPatientReports;

  String get testYourDevice;

  String get connecting;

  String get disconnectDevice;

  String get connectDevice;

  String get connected;

  String get disconnected;

  String get patientRegisteredSuccessfully;

  String get more;

  String get invalidDobToast;

  String get registeredPatient;

  String get noPatientDataFound;

  String get pleaseConnectDevice;

  String get ecgGraph;

  String get hr;

  String get rr;

  String get pr;

  String get qrs;

  String get qt;

  String get qtc;

  String get st;

  String get t;

  String get p;

  String get qrsDeg;

  String get cancel;

  String get ecgSavedSuccessfully;

  String get reportedOn;

  String get vitalEase;

  String get reportDownloadedInDownloadsFolder;

  String get download;

  String get generatingECG;

  String get print;

  String get signUpSuccessToast;

  String get userAlreadyExistsToast;

  String get somethingWentWrongToast;

  String get invalidCredentialsToast;

  String get areYouSureYouWantToLogOut;

  String get systolic;

  String get diastolic;

  String get spo2;

  String get backConformation;

  String get userLimitReachedToast;

  String get userDeletedSuccessToast;

  String get adminPasswordIncorrect;

  String get adminPasswordChangeSuccess;

  String get adminCurrentPasswordIncorrect;

  String get passwordUpdateSuccess;

  String get passwordUpdateFail;

  String get userDeleteSuccess;

  String get adminAccountCreateSuccess;

  String get adminAlreadyExist;

  String get adminAccess;

  String get adminPortal;

  String get enterAdminPassword;

  String get passwordEncrypted;

  String get adminPassword;

  String get verify;

  String get admin;

  String get changeAdminPassword;

  String get currentPassword;

  String get enterCurrentPassword;

  String get currentPasswordIncorrect;

  String get verifyCurrentPassword;

  String get update;

  String get passwordNotMatch;

  String get confirmPassword;

  String get enterPassword;

  String get newPassword;

  String get deleteUser;

  String get changePassword;

  String get createNewUser;

  String get dashboard;

  String get userManagement;

  String get deleteUserConfirmTitle;

  String deleteUserConfirmMessage(String email);

  String get delete;

  String get confirmNewPassword;

  String get enterNewPassword;

  String get minSixCharacters;

  String get newPasswordMustDiffer;

  String changePasswordForUser(String email);

  String get noUsersYet;

  String userLimitReachedBanner(int max);

  String get firstTimeSetup;

  String get createAdminAccountToGetStarted;

  String get createAdminAccount;

  String get adminUsername;

  String get createAdmin;

  // ── Admin Auth ───────────────────────────────────────────────

  String get enterSecretKey;

  String get invalidSupportKey;

  String get enterNewPasswordError;

  String get passwordMinSixChars;

  String get passwordResetSuccess;

  String get forgotAdminPassword;

  String get forgotAdminPasswordDescription;

  String get contactTechnicalSupport;

  String get verifySupportKey;

  String get verifySupportKeyDialogDescription;

  String get anyDeskSecretKey;

  String get secretKeyNeverDisplayed;

  String get verifyKey;

  String get identityVerified;

  String get identityVerifiedDescription;

  String get resetPassword;
}