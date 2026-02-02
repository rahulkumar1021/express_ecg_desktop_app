import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/string_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

import '../../core/constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/hive_service.dart';
import '../../service/hive/model/patient_data_hive.dart';
import 'patient_registration_contract.dart';

class PatientRegistrationBloc
    extends BaseBloc<PatientRegistrationEvent, PatientRegistrationData> {
  PatientRegistrationBloc(this._hiveService) : super(initState) {
    on<InitPatientRegistrationEvent>(_initPatientRegistrationEvent);
    on<SelectTitleEvent>(_selectTitleEvent);
    on<DateOfBirthChangedEvent>(_dateOfBirthChangeEvent);
    on<CommonPatientRegistrationEvent>(_commonPatientRegistrationEvent);
    on<AgeChangedEvent>(_ageChangedEvent);
    on<SelectGenderEvent>(_selectGenderEvent);
    on<SubmitButtonEvent>(_submitButtonEvent);
    on<UpdatePatientRegistrationState>((event, emit) => emit(event.state));
  }

  static PatientRegistrationData get initState =>
      (PatientRegistrationDataBuilder()
            ..state = ScreenState.content
            ..textControllerDateOfBirth = TextEditingController()
            ..textControllerAge = TextEditingController()
            ..patientData = PatientDataHive()
            ..errorMessage = '')
          .build();

  final HiveService _hiveService;

  void _initPatientRegistrationEvent(_, __) =>
      add(UpdatePatientRegistrationState(state.rebuild((u) => u
        ..selectedGender = GenderEnum.male
        ..patientData?.genderId = GenderEnum.male.genderId
        ..patientData?.genderName = GenderEnum.male.genderText
        ..patientData?.salutationId = TitleEnum.mr.titleId
        ..patientData?.reportedPatient = false
        ..patientData?.salutationName = TitleEnum.mr.titleText
        ..selectedTitle = TitleEnum.mr)));

  bool _isValidString() {
    int age = int.tryParse(state.textControllerAge!.text) ?? 0;
    if (state.patientData.salutationId.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().titleEmptyToast));
      return false;
    }
    if (state.patientData.fName.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().firstNameEmptyToast));
      return false;
    }
    if (state.patientData.lName.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().lastNameEmptyToast));
      return false;
    }
    if (state.patientData.mobileNumber.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().mobileNoEmptyToast));
      return false;
    }
    if (state.patientData.mobileNumber?.length !=
        AppConstants.mobileNumberLength) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().mobileNoValidToast));
      return false;
    }
    if (state.textControllerDateOfBirth!.text.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().dobEmptyToast));
      return false;
    }
    if (state.textControllerAge!.text.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().ageEmptyToast));
      return false;
    }
    if (age > AppConstants.ageLimit) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().invalidAgeToast));
      return false;
    }
    if (state.patientData.genderId.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().genderEmptyToast));
      return false;
    }

    if (state.patientData.city.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().emptyCityToast));
      return false;
    }
    if (state.patientData.address.isBlank) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().addressEmptyToast));
      return false;
    }
    return true;
  }

  void _commonPatientRegistrationEvent(
          CommonPatientRegistrationEvent event, __) =>
      add(UpdatePatientRegistrationState(state.rebuild((  u) {
        switch (event.patientRegistrationEventType) {
          case PatientRegistrationEventType.firstNameChanged:
            u.patientData?.fName = event.value.trim();
          case PatientRegistrationEventType.middleNameChanged:
            u.patientData?.mName = event.value.trim();
          case PatientRegistrationEventType.lastNameChanged:
            u.patientData?.lName = event.value.trim();
          case PatientRegistrationEventType.cityChanged:
            u.patientData?.city = event.value.trim();
          case PatientRegistrationEventType.addressChanged:
            u.patientData?.address = event.value.trim();
          case PatientRegistrationEventType.mobileNumberChanged:
            u.patientData?.mobileNumber = event.value.trim();
            case PatientRegistrationEventType.systolic:
            u.patientData?.systolic = event.value.trim();
            case PatientRegistrationEventType.diastolic:
            u.patientData?.diastolic = event.value.trim();
            case PatientRegistrationEventType.spo2:
            u.patientData?.spo2 = event.value.trim();
          case PatientRegistrationEventType.age:
          case PatientRegistrationEventType.dob:
        }
        return u;
      })));

  void _selectTitleEvent(SelectTitleEvent event, __) =>
      add(UpdatePatientRegistrationState(state.rebuild((u) => u
        ..patientData?.salutationId = event.title.titleId
        ..patientData?.reportedPatient = false
        ..patientData?.salutationName = event.title.titleText
        ..selectedTitle = event.title)));

  void _selectGenderEvent(SelectGenderEvent event, __) =>
      add(UpdatePatientRegistrationState(state.rebuild((u) => u
        ..selectedGender = event.gender
        ..patientData?.genderId = event.gender.genderId
        ..patientData?.genderName = event.gender.genderText)));

  void _dateOfBirthChangeEvent(DateOfBirthChangedEvent event, __) {
    String calculatedAge = AppDateUtils.calculateAge(event.dateOfBirth);
    if (calculatedAge.isEmpty) {
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization().invalidDobToast));
      add(UpdatePatientRegistrationState(state.rebuild((u) => u
        ..patientData?.age = ''
        ..patientData?.dob = ''
        ..textControllerDateOfBirth?.text = ''
        ..textControllerAge?.text = '')));
    } else {
      add(UpdatePatientRegistrationState(state.rebuild((u) => u
        ..patientData?.age = calculatedAge
        ..patientData?.dob = event.dateOfBirth
        ..textControllerDateOfBirth?.text = event.dateOfBirth
        ..textControllerAge?.text = calculatedAge)));
    }
  }

  void _ageChangedEvent(AgeChangedEvent event, _) {
    if (event.age.isEmpty) {
      add(UpdatePatientRegistrationState(
        state.rebuild((u) => u
          ..patientData?.age = event.age
          ..textControllerAge?.text = event.age
          ..textControllerDateOfBirth?.clear()),
      ));
    } else {
      int parsedAge = int.parse(event.age);
      DateTime currentDate = DateTime.now();
      DateTime dob = DateTime(
        currentDate.year - parsedAge,
        currentDate.month,
        currentDate.day,
      );
      String birthdate = DateFormat(DateConstants.commonDateFormat).format(dob);
      int cursorPosition = state.textControllerAge?.selection.baseOffset ?? 0;
      String trimmedAge = event.age.trim();
      add(UpdatePatientRegistrationState(
        state.rebuild((u) => u
          ..patientData?.dob = birthdate.trim()
          ..patientData?.age = '${trimmedAge}y'
          ..textControllerAge?.text = trimmedAge
          ..textControllerDateOfBirth?.text = birthdate.trim()),
      ));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (state.textControllerAge != null) {
          int newPosition = cursorPosition.clamp(0, trimmedAge.length);
          state.textControllerAge!.selection = TextSelection.collapsed(offset: newPosition);
        }
      });
    }
  }

  void _submitButtonEvent(_, __) {
    if (_isValidString()) {
      _hiveService.addPatientDataHive(patientDataHive: state.patientData);
      dispatchViewEvent(NavigateScreen(AppRoutes.homeScreen));
      dispatchViewEvent(DisplayMessage(
          type: DisplayMessageType.toast,
          message: AppLocalization.currentLocalization()
              .submitPatientDataSuccessFully));
    }
  }
}
