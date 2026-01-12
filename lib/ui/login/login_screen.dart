import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/context_extensions.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';

import '../../bloc/login/login_bloc.dart';
import '../../bloc/login/login_data.dart';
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
import '../common/buttons/text_button.dart';
import '../common/common_app_bar.dart';
import '../full_screen_error/full_screen_error.dart';
import '../home/home_screen.dart';
import '../signup/signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends BaseState<LoginBloc, LoginScreen> {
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
      case AppRoutes.homeScreen:
        navigatorKey.currentContext?.pushAndRemoveUntil(
          settings: RouteSettings(name: screen.target),
          builder: (_) => const HomeScreen(),
        );
      case AppRoutes.signUpScreen:
        navigatorKey.currentContext?.push(
          settings: RouteSettings(name: screen.target),
          builder: (_) => const SignUpScreen(),
        );
    }
  }

  @override
  void initState() {
    super.initState();
    bloc.add(InitLoginEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: AppLocalization.currentLocalization().login,
      ),
      backgroundColor: AppColors.primaryBlue1,
      body: SafeArea(
        child: BlocProvider<LoginBloc>(
          create: (_) => bloc,
          child: BlocBuilder<LoginBloc, LoginData>(
            builder: (_, __) => _MainContent(bloc: bloc),
          ),
        ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final LoginBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const SizedBox();
      case ScreenState.content:
        return _LoginContent(bloc: bloc);
      default:
        return FullScreenError(
          message: bloc.state.errorMessage!,
          onRetryTap: () => bloc.add(InitLoginEvent()),
        );
    }
  }
}

class _LoginContent extends StatelessWidget {
  final LoginBloc bloc;

  const _LoginContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Dimens.paddingXMedium),
      child: Column(
        children: [
          const Spacer(),
          const _SignUpLogoContent(),
          const Spacer(),
          _LoginContainerContent(bloc: bloc),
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
              const _LoginSectionTitle(),
              const Gap(Dimens.spaceXLarge),
              _LoginTextField(bloc: bloc),
              const Gap(Dimens.space4xSmall),
              _LoginButton(
                isLoading: bloc.state.isButtonLoading,
                onTap: () => bloc.add(LoginButtonTapEvent()),
              ),
              const Gap(Dimens.space2xSmall),
              _SignUpButton(onTap: () => bloc.add(SignUpButtonTapEvent())),
            ],
          ),
        ));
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
          color: AppColors.loginPageLoginTextColor),
    );
  }
}

class _LoginTextField extends StatelessWidget {
  final LoginBloc bloc;

  const _LoginTextField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: LoginTextFieldEnum.values
          .map(
            (toElement) => _CommonTextField(
              bloc: bloc,
              loginTextFieldEnum: toElement,
              isPassword: toElement == LoginTextFieldEnum.password,
            ),
          )
          .toList(),
    );
  }
}

class _CommonTextField extends StatelessWidget {
  final LoginBloc bloc;
  final LoginTextFieldEnum loginTextFieldEnum;
  final bool isPassword;

  const _CommonTextField({
    required this.bloc,
    required this.loginTextFieldEnum,
    required this.isPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimens.space2xSmall),
      child: AppTextField(
        errorText: bloc.getErrorText(loginTextFieldEnum),
        isMandatory: true,
        labelText: loginTextFieldEnum.title,
        suffixIconType:
            isPassword ? TextFieldSuffixIconType.showObscureText : null,
        obscureText: isPassword,
        textEditingController: bloc.getController(
          loginTextFieldEnum: loginTextFieldEnum,
        ),
        onTapOutside: () => navigatorKey.currentContext?.hideKeyboard(),
        textChanged: (text) => bloc.add(
          TextChangeEvent(
            text: text,
            loginTextFieldEnum: loginTextFieldEnum,
          ),
        ),
      ),
    );
  }
}

class _LoginButton extends StatelessWidget {
  final bool isLoading;
  final Function() onTap;

  const _LoginButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppElevatedButton(
      title: AppLocalization.currentLocalization().login,
      isLoading: isLoading,
      onTap: onTap,
    );
  }
}

class _SignUpButton extends StatelessWidget {
  final Function() onTap;

  const _SignUpButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppTextButton(
      title: AppLocalization.currentLocalization().signUp,
      onTap: onTap,
      isShowUnderLine: true,
    );
  }
}
