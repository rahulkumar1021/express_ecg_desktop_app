import 'package:flutter/services.dart';

import '../../localization/app_localization.dart';
import 'enum.dart';
import 'images.dart';

extension SharedPreferenceStoreExtractor on SharedPreferenceStore {
  String get preferenceKey => name;

  Type get getRuntimeType {
    switch (this) {
      case SharedPreferenceStore.IS_USER_LOGGED_IN:
        return bool;
      case SharedPreferenceStore.USER_DETAILS:
        return String;
    }
  }
}

extension ImageIcon on TextFieldSuffixIconType {
  static String _imageIcon(TextFieldSuffixIconType val) {
    switch (val) {
      case TextFieldSuffixIconType.cancel:
        return Images.cancel;
      case TextFieldSuffixIconType.showObscureText:
        return Images.showObscureText;
      case TextFieldSuffixIconType.hideObscureText:
        return Images.hideObscureText;
    }
  }

  String get imageIcon => _imageIcon(this);
}


extension LoginTextFieldEnumExtention on LoginTextFieldEnum {
  String get title {
    switch (this) {
      case LoginTextFieldEnum.userName:
        return 'UserName';
      case LoginTextFieldEnum.password:
        return 'Password';
    }
  }
}


extension HomeScreenContainerExtension on HomeScreenContainer {
  String get homeContainerTitleText {
    switch (this) {
      case HomeScreenContainer.registration:
        return AppLocalization.currentLocalization().registerYourPatientHere;
        case HomeScreenContainer.captureECG:
        return AppLocalization.currentLocalization().captureECG;
      case HomeScreenContainer.patients:
        return AppLocalization.currentLocalization().patients;
    }
  }
}

extension SupportButtonExtension on SupportButton {
  String get supportButtonText {
    switch (this) {
      case SupportButton.technicalSupport:
        return AppLocalization.currentLocalization().technicalSupport;
      case SupportButton.customerSupport:
        return AppLocalization.currentLocalization().customerSupport;
    }
  }
}

extension PatientRegistrationFieldsExtension on PatientRegistrationEventType {
  String get titleText {
    switch (this) {
      case PatientRegistrationEventType.firstNameChanged:
        return AppLocalization.currentLocalization().firstName;
      case PatientRegistrationEventType.middleNameChanged:
        return AppLocalization.currentLocalization().middleName;
      case PatientRegistrationEventType.lastNameChanged:
        return AppLocalization.currentLocalization().lastName;
      case PatientRegistrationEventType.mobileNumberChanged:
        return AppLocalization.currentLocalization().mobile;
      case PatientRegistrationEventType.dob:
        return AppLocalization.currentLocalization().dob;
      case PatientRegistrationEventType.age:
        return AppLocalization.currentLocalization().age;
      case PatientRegistrationEventType.cityChanged:
        return AppLocalization.currentLocalization().city;
      case PatientRegistrationEventType.addressChanged:
        return AppLocalization.currentLocalization().address;
        case PatientRegistrationEventType.systolic:
        return AppLocalization.currentLocalization().systolic;
        case PatientRegistrationEventType.diastolic:
        return AppLocalization.currentLocalization().diastolic;
        case PatientRegistrationEventType.spo2:
        return AppLocalization.currentLocalization().spo2;
    }
  }

  bool get isMandatory {
    switch (this) {
      case PatientRegistrationEventType.middleNameChanged:
      case PatientRegistrationEventType.mobileNumberChanged:
      case PatientRegistrationEventType.addressChanged:
      case PatientRegistrationEventType.cityChanged:
      case PatientRegistrationEventType.systolic:
      case PatientRegistrationEventType.diastolic:
      case PatientRegistrationEventType.spo2:
        return false;
      default:
        return true;
    }
  }

  TextInputType get keyboardType {
    switch (this) {
      case PatientRegistrationEventType.firstNameChanged:
      case PatientRegistrationEventType.middleNameChanged:
      case PatientRegistrationEventType.lastNameChanged:
      case PatientRegistrationEventType.cityChanged:
        return TextInputType.name;
      case PatientRegistrationEventType.dob:
      case PatientRegistrationEventType.addressChanged:
        return TextInputType.multiline;
      case PatientRegistrationEventType.mobileNumberChanged:
      case PatientRegistrationEventType.systolic:
      case PatientRegistrationEventType.diastolic:
      case PatientRegistrationEventType.spo2:
      case PatientRegistrationEventType.age:
        return TextInputType.number;
    }
  }

  List<TextInputFormatter>? get inputFormatters {
    switch (this) {
      case PatientRegistrationEventType.firstNameChanged:
      case PatientRegistrationEventType.middleNameChanged:
      case PatientRegistrationEventType.lastNameChanged:
        return [
          FilteringTextInputFormatter.deny(RegExp(r'[\\/:*?"<>|]')),
        ];
      case PatientRegistrationEventType.cityChanged:
        return [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))];
      case PatientRegistrationEventType.mobileNumberChanged:
      case PatientRegistrationEventType.systolic:
      case PatientRegistrationEventType.diastolic:
      case PatientRegistrationEventType.spo2:
      case PatientRegistrationEventType.age:
        return [FilteringTextInputFormatter.digitsOnly];
      default:
        return null;
    }
  }

  int? get maxLength {
    switch (this) {
      case PatientRegistrationEventType.firstNameChanged:
      case PatientRegistrationEventType.middleNameChanged:
      case PatientRegistrationEventType.lastNameChanged:
        return 15;
      case PatientRegistrationEventType.mobileNumberChanged:
        return 10;
      case PatientRegistrationEventType.cityChanged:
        return 25;
      case PatientRegistrationEventType.addressChanged:
        return 150;
      case PatientRegistrationEventType.systolic:
      case PatientRegistrationEventType.diastolic:
      case PatientRegistrationEventType.spo2:
        return 3;
      default:
        return null;
    }
  }
}

extension TitleEnumExtension on TitleEnum {
  String get titleText {
    switch (this) {
      case TitleEnum.mr:
        return AppLocalization.currentLocalization().mr;
      case TitleEnum.ms:
        return AppLocalization.currentLocalization().ms;
      case TitleEnum.mrs:
        return AppLocalization.currentLocalization().mrs;
    }
  }

  String get titleId {
    switch (this) {
      case TitleEnum.mr:
        return '1';
      case TitleEnum.ms:
        return '2';
      case TitleEnum.mrs:
        return '3';
    }
  }
}

extension GenderEnumExtension on GenderEnum {
  String get genderText {
    switch (this) {
      case GenderEnum.male:
        return AppLocalization.currentLocalization().male;
      case GenderEnum.female:
        return AppLocalization.currentLocalization().female;
    }
  }

  String get genderId {
    switch (this) {
      case GenderEnum.male:
        return '1';
      case GenderEnum.female:
        return '2';
    }
  }
}
