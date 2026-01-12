import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/context_extensions.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';

import '../../bloc/signup/signup_bloc.dart';
import '../../bloc/signup/signup_data.dart';
import '../../core/constants.dart';
import '../../core/utils/app_enums_extensions.dart';
import '../../core/utils/colors.dart';
import '../../core/utils/dimens.dart';
import '../../core/utils/enum.dart';
import '../../core/utils/images.dart';
import '../../core/utils/routes.dart';
import '../../core/utils/styles.dart';
import '../../core/utils/toast.dart';
import '../../localization/app_localization.dart';
import '../common/app_text_field.dart';
import '../common/app_toast.dart';
import '../common/buttons/elevated_button.dart';
import '../common/common_app_bar.dart';
import '../full_screen_error/full_screen_error.dart';
import '../login/login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends BaseState<SignUpBloc, SignUpScreen> {
  @override
  void onViewEvent(ViewAction event) {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        _buildHandleMessage(event as DisplayMessage);
      case const (NavigateScreen):
        _buildHandleActionEvent(event as NavigateScreen);
    }
  }

  void _buildHandleMessage(DisplayMessage displayMessage) {
    final message = displayMessage.message;
    final type = displayMessage.type;
    switch (type) {
      case DisplayMessageType.toast:
        showToast(AppToast(message: message!), context);
      default:
        break;
    }
  }

  void _buildHandleActionEvent(NavigateScreen screen) async {
    switch (screen.target) {
      case AppRoutes.loginScreen:
        navigatorKey.currentContext?.pushAndRemoveUntil(
          settings: RouteSettings(name: screen.target),
          builder: (_) => const LoginScreen(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue1,
      appBar: CommonAppBar(
        title: AppLocalization.currentLocalization().signUpScreen,
      ),
      body: SafeArea(
        child: BlocProvider<SignUpBloc>(
          create: (_) => bloc,
          child: BlocBuilder<SignUpBloc, SignUpData>(
            builder: (_, __) => _MainContent(bloc: bloc),
          ),
        ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final SignUpBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const SizedBox();
      case ScreenState.content:
        return _SignUpContent(bloc: bloc);
      default:
        return FullScreenError(
          message: bloc.state.errorMessage!,
          onRetryTap: () {},
        );
    }
  }
}

class _SignUpContent extends StatelessWidget {
  final SignUpBloc bloc;

  const _SignUpContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimens.paddingXMedium),
      child: Column(
        children: [
          const Spacer(),
          const _SignUpLogoContent(),
          const Spacer(),
          _SignUpContainerContent(bloc: bloc),
        ],
      ),
    );
  }
}

class _SignUpLogoContent extends StatelessWidget {
  const _SignUpLogoContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimens.spaceLarge),
      child: Column(
        children: [
          SvgPicture.asset(Images.expressECGLogo,height: Dimens.container2xSmall),
          const Gap(Dimens.spaceSmall),
          Text(
            AppLocalization.currentLocalization().ecgServiceAtYourDoorStep,
            style: AppFontTextStyles.buttonTextStyle().copyWith(
                fontSize: Dimens.fontSizeTwenty,
                color: AppColors.white,
                height: Dimens.textHeight2xLarge),
          ),
        ],
      ),
    );
  }
}

class _SignUpContainerContent extends StatelessWidget {
  final SignUpBloc bloc;
  const _SignUpContainerContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.maxFinite,
        decoration: ShapeDecoration(
          color: AppColors.shapeDecorationContainerColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(Dimens.radius3xLarge),
              bottomLeft: Radius.circular(Dimens.radius3xLarge),
              topRight: Radius.circular(Dimens.radius3xLarge),
              bottomRight: Radius.circular(Dimens.radius3xLarge),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(
              left: Dimens.radius3xLarge,
              right: Dimens.radius3xLarge,
              top: Dimens.radius3xLarge,
              bottom: Dimens.icon2xSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const _SignUpSectionTitle(),
              const Gap(Dimens.spaceXLarge),
              _SignUpTextField(bloc: bloc),
              const Gap(Dimens.spaceMedium),
              _SignUpButton(
                onTap: () => bloc.add(SignUpTapEvent()),
                isLoading: bloc.state.isLoginButtonLoading ?? false,
              ),
            ],
          ),
        ));
  }
}

class _SignUpSectionTitle extends StatelessWidget {
  const _SignUpSectionTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalization.currentLocalization().signUp,
      style: AppFontTextStyles.textStyleBold().copyWith(
          fontSize: Dimens.fontSizeTwentyFour,
          color: AppColors.loginPageLoginTextColor),
    );
  }
}

class _SignUpTextField extends StatelessWidget {
  final SignUpBloc bloc;

  const _SignUpTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: LoginTextFieldEnum.values
          .map(
            (toElement) => _CommonTextField(
              bloc: bloc,
              loginTextFieldEnum: toElement,
              isPasswordText: toElement == LoginTextFieldEnum.password,
            ),
          )
          .toList(),
    );
  }
}

class _CommonTextField extends StatelessWidget {
  final SignUpBloc bloc;
  final LoginTextFieldEnum loginTextFieldEnum;
  final bool isPasswordText;

  const _CommonTextField({
    required this.bloc,
    required this.loginTextFieldEnum,
    required this.isPasswordText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimens.space2xSmall),
      child: AppTextField(
        backgroundColor: AppColors.white,
          filled: true,
          errorText: bloc.getErrorText(loginTextFieldEnum),
          isMandatory: true,
          labelText: loginTextFieldEnum.title,
          onSubmitted: (_) =>
              isPasswordText ? bloc.add(SignUpTapEvent()) : null,
          textEditingController: bloc.getTextController(
            loginTextFieldEnum: loginTextFieldEnum,
          ),
          textInputAction:
              !isPasswordText ? TextInputAction.next : TextInputAction.done,
          onTapOutside: () => navigatorKey.currentContext?.hideKeyboard(),
          suffixIconType:
              isPasswordText ? TextFieldSuffixIconType.showObscureText : null,
          obscureText: isPasswordText,
          textChanged: (text) => bloc.add(TextChangeEvent(
                text: text,
                loginTextFieldEnum: loginTextFieldEnum,
              ))),
    );
  }
}

class _SignUpButton extends StatelessWidget {
  final Function() onTap;
  final bool isLoading;

  const _SignUpButton({required this.onTap, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return AppElevatedButton(
      title: AppLocalization.currentLocalization().signUp,
      hasBorder: true,
      onTap: onTap,
      isLoading: isLoading,
    );
  }
}
