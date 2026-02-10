import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:gap/gap.dart';

import '../../bloc/patient_registration/patient_registration_bloc.dart';
import '../../bloc/patient_registration/patient_registration_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../common/app_loader.dart';
import '../common/app_radio_items.dart';
import '../common/app_text_field.dart';
import '../common/app_toast.dart';
import '../common/buttons/elevated_button.dart';
import '../common/common_app_bar.dart';
import '../common/confirmation_alert_dialog.dart';
import '../full_screen_error/full_screen_error.dart';
import '../home/home_screen.dart';

class PatientRegistrationScreen extends StatefulWidget {
  const PatientRegistrationScreen({super.key});

  @override
  State<PatientRegistrationScreen> createState() =>
      _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState
    extends BaseState<PatientRegistrationBloc, PatientRegistrationScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitPatientRegistrationEvent());
  }

  @override
  void onViewEvent(ViewAction event) async {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        buildHandleMessage(event as DisplayMessage);
      case const (NavigateScreen):
        buildHandleActionEvent(event as NavigateScreen);
    }
  }

  void buildHandleMessage(DisplayMessage displayMessage) {
    final message = displayMessage.message;
    final type = displayMessage.type;
    switch (type) {
      case DisplayMessageType.toast:
        context.hideKeyboard();
        context.showToast(AppToast(message: message!));
      case DisplayMessageType.dialog:
        showDialog(
          context: context,
          builder: (BuildContext context) => ConfirmationAlertDialog(
            message: message ?? '',
            positiveButtonTitle:
                AppLocalization.currentLocalization().ok.toUpperCase(),
          ),
        );
      default:
        break;
    }
  }

  Future<void> buildHandleActionEvent(NavigateScreen screen) async {
    switch (screen.target) {
      case AppRoutes.homeScreen:
        navigatorKey.currentContext?.pushAndRemoveUntil(
          settings: RouteSettings(
            name: screen.target,
          ),
          builder: (context) => const HomeScreen(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: CommonAppBar(
        title: AppLocalization.currentLocalization().addNewPatient,
        centerTitle: true,
        hideLeading: false,
      ),
      body: SafeArea(
        child: BlocProvider<PatientRegistrationBloc>(
          create: (_) => bloc,
          child: BlocBuilder<PatientRegistrationBloc, PatientRegistrationData>(
            builder: (_, __) => _MainContent(bloc: bloc),
          ),
        ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final PatientRegistrationBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const AppLoader();
      case ScreenState.content:
        return _ResponsivePatientDetailsView(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage!,
            onRetryTap: () {
              /// NOTE : retry event : bloc.add(<event_name>)
            });
    }
  }
}

class _ResponsivePatientDetailsView extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _ResponsivePatientDetailsView({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final isDesktop = width > 600;
        final isLandscape = width > height;

        return Padding(
          padding: const EdgeInsets.all(Dimens.space2xSmall),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: _buildFormContent(
                    isDesktop: isDesktop,
                    isLandscape: isLandscape,
                  ),
                ),
              ),
              const Gap(Dimens.space2xSmall),
              _NextButton(onTap: () => bloc.add(SubmitButtonEvent())),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFormContent({
    required bool isDesktop,
    required bool isLandscape,
  }) {
    if (isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap(Dimens.space2xSmall),
                    _CommonRadioButtonsTitleView(
                        titleText:
                            AppLocalization.currentLocalization().selectTitle),
                    const Gap(Dimens.space4xSmall),
                    _TitleSection(bloc: bloc),
                    const Gap(Dimens.spaceXMedium),
                    _FirstNameTextField(bloc: bloc),
                    const Gap(Dimens.spaceSmall),
                    _LastNameTextField(bloc: bloc),
                    const Gap(Dimens.spaceSmall),
                    _MobileTextField(bloc: bloc),
                    const Gap(Dimens.spaceXMedium),
                    _AddressTextField(bloc: bloc),
                  ],
                ),
              ),
              const Gap(Dimens.spaceXMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CommonRadioButtonsTitleView(
                        titleText:
                            AppLocalization.currentLocalization().gender),
                    const Gap(Dimens.space4xSmall),
                    _GenderSection(bloc: bloc),
                    const Gap(Dimens.spaceLarge),
                    _MiddleNameTextField(bloc: bloc),
                    const Gap(Dimens.spaceXMedium),
                    _BirthDateViews(bloc: bloc),
                    const Gap(Dimens.spaceXMedium),
                    _CityTextField(bloc: bloc),
                    const Gap(Dimens.spaceXMedium),
                    _VitalsFields(bloc: bloc),
                  ],
                ),
              ),
            ],
          ),
          const Gap(Dimens.space4xLarge),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gap(Dimens.space2xSmall),
          _CommonRadioButtonsTitleView(
              titleText: AppLocalization.currentLocalization().selectTitle),
          const Gap(Dimens.space4xSmall),
          _TitleSection(bloc: bloc),
          const Gap(Dimens.spaceXMedium),
          _FirstNameTextField(bloc: bloc),
          const Gap(Dimens.spaceSmall),
          _MiddleNameTextField(bloc: bloc),
          const Gap(Dimens.spaceSmall),
          _LastNameTextField(bloc: bloc),
          const Gap(Dimens.spaceXMedium),
          _MobileTextField(bloc: bloc),
          const Gap(Dimens.spaceXMedium),
          _BirthDateViews(bloc: bloc),
          _CommonRadioButtonsTitleView(
              titleText: AppLocalization.currentLocalization().gender),
          const Gap(Dimens.space4xSmall),
          _GenderSection(bloc: bloc),
          const Gap(Dimens.spaceXMedium),
          _CityTextField(bloc: bloc),
          const Gap(Dimens.spaceXMedium),
          _VitalsFields(bloc: bloc),
          const Gap(Dimens.space4xLarge),
          _AddressTextField(bloc: bloc),
        ],
      );
    }
  }
}

class _CommonRadioButtonsTitleView extends StatelessWidget {
  const _CommonRadioButtonsTitleView({required this.titleText});

  final String titleText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _HeadingTitleText(titleText: titleText),
        Text(' *',
            style: AppFontTextStyles.textStyleMedium().copyWith(
                color: AppColors.red, fontSize: Dimens.fontSizeFourteen))
      ],
    );
  }
}

class _BirthDateViews extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _BirthDateViews({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DobTextField(bloc: bloc),
        const Gap(Dimens.spaceXMedium),
        _AgeTextField(bloc: bloc)
      ],
    );
  }
}

class _GenderSection extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _GenderSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return AppRadioButtons<GenderEnum>(
        itemLabel: (GenderEnum radioButtonOptionModel) =>
            radioButtonOptionModel.genderText,
        options: GenderEnum.values,
        selectedValue: bloc.state.selectedGender ?? GenderEnum.male,
        onChanged: (value) => bloc.add(SelectGenderEvent(gender: value)));
  }
}

class _TitleSection extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _TitleSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return AppRadioButtons<TitleEnum>(
      itemLabel: (TitleEnum radioButtonOptionModel) =>
          radioButtonOptionModel.titleText,
      options: TitleEnum.values,
      selectedValue: bloc.state.selectedTitle ?? TitleEnum.mr,
      onChanged: (value) => bloc.add(SelectTitleEvent(title: value)),
    );
  }
}

class _FirstNameTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _FirstNameTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.firstNameChanged,
      bloc: bloc,
    );
  }
}

class _MiddleNameTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _MiddleNameTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.middleNameChanged,
      bloc: bloc,
    );
  }
}

class _LastNameTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _LastNameTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.lastNameChanged,
      bloc: bloc,
    );
  }
}

class _MobileTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _MobileTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.mobileNumberChanged,
      bloc: bloc,
    );
  }
}

class _DobTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _DobTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppTextField(
        readOnly: true,
        isMandatory: true,
        labelText: AppLocalization.currentLocalization().dob,
        textInputAction: TextInputAction.next,
        textEditingController: bloc.state.textControllerDateOfBirth,
        onTap: () => _selectDate(context),
      ),
    );
  }

  void _selectDate(BuildContext context) async {
    context.hideKeyboard();
    final selected = await showDatePicker(
        context: context,
        initialDate: bloc.state.textControllerDateOfBirth!.text.isNotEmpty
            ? DateFormat(DateConstants.commonDateFormat)
                .parse(bloc.state.textControllerDateOfBirth!.text)
            : DateTime.now(),
        firstDate: DateTime(1947),
        lastDate: DateTime.now());
    if (selected != null) {
      bloc.add(DateOfBirthChangedEvent(
          dateOfBirth: AppDateUtils.dateToString(selected,
              dateFormat: DateConstants.commonDateFormat)));
    }
  }
}

class _AgeTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _AgeTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppTextField(
        isMandatory: true,
        inputFormatters: PatientRegistrationEventType.age.inputFormatters,
        maxLength: 3,
        keyboardType: TextInputType.number,
        labelText: AppLocalization.currentLocalization().age,
        textInputAction: TextInputAction.next,
        textEditingController: bloc.state.textControllerAge,
        textChanged: (age) => bloc.add(AgeChangedEvent(age: age)),
      ),
    );
  }
}

class _CityTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _CityTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.cityChanged,
      bloc: bloc,
    );
  }
}

class _AddressTextField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _AddressTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.addressChanged,
      bloc: bloc,
    );
  }
}

class _VitalsFields extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _VitalsFields({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 350) {
          return Column(
            children: [
              _SystolicField(bloc: bloc),
              const Gap(Dimens.spaceSmall),
              _DiastolicField(bloc: bloc),
              const Gap(Dimens.spaceSmall),
              _Spo2Field(bloc: bloc),
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: _SystolicField(bloc: bloc)),
            const Gap(Dimens.spaceXMedium),
            Expanded(child: _DiastolicField(bloc: bloc)),
            const Gap(Dimens.spaceXMedium),
            Expanded(child: _Spo2Field(bloc: bloc)),
          ],
        );
      },
    );
  }
}

class _SystolicField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _SystolicField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.systolic,
      bloc: bloc,
    );
  }
}

class _DiastolicField extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _DiastolicField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.diastolic,
      bloc: bloc,
    );
  }
}

class _Spo2Field extends StatelessWidget {
  final PatientRegistrationBloc bloc;

  const _Spo2Field({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return _CommonTextField(
      field: PatientRegistrationEventType.spo2,
      bloc: bloc,
    );
  }
}

class _NextButton extends StatelessWidget {
  final Function()? onTap;

  const _NextButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppElevatedButton(
      onTap: onTap,
      titleTextStyle:
          AppFontTextStyles.buttonTextStyle().copyWith(color: AppColors.white),
      title: AppLocalization.currentLocalization().submit,
    );
  }
}

class _HeadingTitleText extends StatelessWidget {
  final String titleText;

  const _HeadingTitleText({required this.titleText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: Dimens.space5xSmall,
        left: Dimens.space4xSmall,
      ),
      child: Text(
        titleText,
        style: AppFontTextStyles.textStyleMedium().copyWith(
            fontSize: Dimens.fontSizeFourteen,
            color: AppColors.regularTextColor),
      ),
    );
  }
}

class _CommonTextField extends StatelessWidget {
  final PatientRegistrationEventType field;
  final PatientRegistrationBloc bloc;

  const _CommonTextField({required this.field, required this.bloc});

  @override
  Widget build(BuildContext context) {
    List<TextInputFormatter>? formatters = field.inputFormatters;

    if (field == PatientRegistrationEventType.firstNameChanged ||
        field == PatientRegistrationEventType.middleNameChanged ||
        field == PatientRegistrationEventType.lastNameChanged ||
        field == PatientRegistrationEventType.cityChanged) {
      formatters = [
        ...?field.inputFormatters,
        _NameFormatter(),
      ];
    }

    return AppTextField(
      isMandatory: field.isMandatory,
      textCapitalization: TextCapitalization.words,
      keyboardType: field.keyboardType,
      inputFormatters: formatters,
      labelText: field.titleText,
      maxLength: field.maxLength,
      maxLines: field == PatientRegistrationEventType.addressChanged ? 3 : 1,
      textChanged: (value) => bloc.add(CommonPatientRegistrationEvent(
        value: value,
        patientRegistrationEventType: field,
      )),
      textInputAction: field == PatientRegistrationEventType.addressChanged
          ? TextInputAction.newline
          : TextInputAction.next,
    );
  }
}

class _NameFormatter extends TextInputFormatter {
  final RegExp _allowed = RegExp(r'[A-Za-z]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String filtered = newValue.text;
    filtered = filtered.split('').where((c) => _allowed.hasMatch(c)).join('');
    if (filtered.isNotEmpty) {
      filtered = filtered.substring(0, 1).toUpperCase() +
          (filtered.length > 1 ? filtered.substring(1).toLowerCase() : '');
    }

    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}
