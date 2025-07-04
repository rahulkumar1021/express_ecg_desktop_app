import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_express_ecg_desktop_app/ui/common/app_inkwell.dart';
import 'package:flutter_express_ecg_desktop_app/ui/common/app_text_field.dart';
import 'package:flutter_express_ecg_desktop_app/ui/common/app_toast.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../bloc/login/login_bloc.dart';
import '../../bloc/login/login_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../common/app_loader.dart';
import '../common/buttons/elevated_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends BaseState<LoginBloc, LoginScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitLoginEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.loginPageBackgroundColor,
      body: SafeArea(
        child: BlocProvider<LoginBloc>(
          create: (BuildContext context) => bloc,
          child: BlocBuilder<LoginBloc, LoginData>(
            builder: (BuildContext context, LoginData data) {
              return _LoginSection(data: data, bloc: bloc);
            },
          ),
        ),
      ),
    );
  }

  @override
  void onViewEvent(ViewAction event) async {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        buildHandleMessage(event as DisplayMessage);
        break;
      case const (NavigateScreen):
        buildHandleActionEvent(event as NavigateScreen);
        break;
    }
  }

  void buildHandleMessage(DisplayMessage displayMessage) {
    final message = displayMessage.message;
    final type = displayMessage.type;
    switch (type) {
      case DisplayMessageType.toast:
        context.showToast(AppToast(message: message!));
        break;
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
          builder: (context) => const SizedBox(),
        );
        break;
    }
  }
}

class _LoginSection extends StatelessWidget {
  const _LoginSection({required this.bloc, required this.data});

  final LoginBloc bloc;
  final LoginData data;

  @override
  Widget build(BuildContext context) {
    switch (data.state) {
      case ScreenState.loading:
        return const Center(child: AppLoader());
      case ScreenState.content:
        return _LoginBodyContent(bloc: bloc, data: data);
      default:
        return const Center(child: CircularProgressIndicator());
    }
  }
}

class _LoginBodyContent extends StatelessWidget {
  const _LoginBodyContent({required this.bloc, required this.data});

  final LoginBloc bloc;
  final LoginData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Spacer(),
        const _LoginScreenLogoContent(),
        const Spacer(),
        _LoginContainerContent(bloc: bloc),
      ],
    );
  }
}

class _LoginScreenLogoContent extends StatelessWidget {
  const _LoginScreenLogoContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimens.spaceXMedium),
      child: Column(
        children: [
          SvgPicture.asset(Images.logout),
          Gap(Dimens.space3xSmall),
          Text(
            AppLocalization.currentLocalization().ecgServiceAtYourDoorStep,
            style: AppFontTextStyles.buttonTextStyle().copyWith(
              fontSize: Dimens.fontSizeFourteen,
              color: AppColors.white,
              height: Dimens.textHeight2xLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginContainerContent extends StatelessWidget {
  final LoginBloc bloc;
  const _LoginContainerContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      decoration: ShapeDecoration(
        color: AppColors.shapeDecorationContainerColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(Dimens.radius2xLarge),
            topRight: Radius.circular(Dimens.radius2xLarge),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: Dimens.radius2xLarge,
          right: Dimens.radius2xLarge,
          top: Dimens.radius2xLarge,
          bottom: Dimens.radius2xLarge,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const _LoginSectionTitle(),
            const Gap(Dimens.space3xSmall),
            _CommonTextField(
                loginTextFieldType: LoginTextFieldEnum.userName, bloc: bloc),
            const Gap(Dimens.space3xSmall),
            _CommonTextField(
                loginTextFieldType: LoginTextFieldEnum.password, bloc: bloc),
            const Gap(Dimens.space3xSmall),
            _RememberMeChecked(bloc: bloc),
            const Gap(Dimens.space3xSmall),
            _LoginButton(
              isLoading: bloc.state.isLoginButtonLoading,
              onTap: () {
                context.hideKeyboard();
                bloc.add(LoginButtonTapEvent());
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginSectionTitle extends StatelessWidget {
  const _LoginSectionTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalization.currentLocalization().login,
      style: AppFontTextStyles.textStyleBold().copyWith(
        fontSize: Dimens.fontSizeTwentyFour,
        color: AppColors.loginPageLoginTextColor,
      ),
    );
  }
}

class _CommonTextField extends StatelessWidget {
  final LoginTextFieldEnum loginTextFieldType;
  final LoginBloc bloc;

  const _CommonTextField(
      {required this.loginTextFieldType, required this.bloc});

  @override
  Widget build(_) {
    return AppTextField(
        textEditingController:
            bloc.getTextEditingController(loginTextFieldType),
        labelText: loginTextFieldType.labelText,
        obscureText: loginTextFieldType.obscureText,
        suffixIconType: loginTextFieldType.textFieldSuffixIconType,
        textInputAction: loginTextFieldType.textInputAction,
        textChanged: (text) => bloc.add(
            TextChangeEvent(textFieldType: loginTextFieldType, text: text)),
        onSubmitted: (_) => loginTextFieldType == LoginTextFieldEnum.password
            ? bloc.add(LoginButtonTapEvent())
            : null);
  }
}

class _LoginButton extends StatelessWidget {
  final bool isLoading;
  final Function() onTap;
  const _LoginButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppElevatedButton(
      height: Dimens.textFieldHeightMedium,
      width: double.maxFinite,
      title: AppLocalization.currentLocalization().login,
      isLoading: isLoading,
      onTap: onTap,
    );
  }
}

class _RememberMeChecked extends StatelessWidget {
  final LoginBloc bloc;
  const _RememberMeChecked({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Transform.scale(
          scale: Dimens.textHeight2xLarge,
          child: Checkbox(
            side: BorderSide(color: AppColors.regularTextColor),
            activeColor: AppColors.radioItemSelectionColor,
            value: bloc.state.rememberMeChecked,
            onChanged: (_) => bloc.add(RememberMeCheckedEvent(
              rememberMeChecked: !bloc.state.rememberMeChecked,
            )),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimens.padding4xSmall),
            ),
          ),
        ),
        AppInkWell(
          onTap: () => bloc.add(RememberMeCheckedEvent(
            rememberMeChecked: !bloc.state.rememberMeChecked,
          )),
          child: Text(
            AppLocalization.currentLocalization().rememberMe,
            style: AppFontTextStyles.textStyleMedium().copyWith(
              fontSize: Dimens.fontSizeSixteen,
              color: AppColors.titleText,
            ),
          ),
        ),
      ],
    );
  }
}
