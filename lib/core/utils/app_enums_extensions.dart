import '../../localization/app_localization.dart';
import 'enum.dart';
import 'images.dart';

extension SharedPreferenceStoreExtractor on SharedPreferenceStore {
  String get preferenceKey => name;

  Type get getRuntimeType {
    switch (this) {
      case SharedPreferenceStore.IS_USER_LOGIN_STATUS:
        return bool;
      case SharedPreferenceStore.USER_INFO:
      case SharedPreferenceStore.CARE_PROVIDER:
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

extension HomeScreenContainerExtension on HomeScreenContainer {
  String get homeContainerTitleText {
    switch (this) {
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
