// ignore_for_file: prefer_interpolation_to_compose_strings, constant_identifier_names

/// Production
const String API_URL_IN = 'https://medicodb.in/';
const String API_URL_LIVE = 'https://medicodb.com/';
const String API_URL_HEALTHCARE = 'https://smarthealth.care/';
const String API_URL = API_URL_LIVE;

const String API_KEY = 'api_key';
const String API_TOKEN_KEY = 'token_key';

abstract class Apis {
  static const login = API_URL + 'appUserAuthenticationEmployee.do';
  static const companyWebsite = 'https://artemhealthtech.com/';
}
