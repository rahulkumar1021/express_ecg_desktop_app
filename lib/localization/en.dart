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

  //mainScreen
  @override
  String get home => 'Home';

  @override
  String get tutorials => 'Tutorials';

  @override
  String get testDevice => 'Test Device';

  @override
  String get configuration => 'Configuration';

  @override
  String get more => 'More';
}
