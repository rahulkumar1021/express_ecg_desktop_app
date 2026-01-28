import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/context_extensions.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';

import '../../bloc/login/login_bloc.dart';
import '../../bloc/login/login_data.dart';
import '../../core/constants.dart';
import '../../core/utils/app_enums_extensions.dart';
import '../../core/utils/colors.dart';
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
    final horizontalPadding = (100.w > 600) ? 5.w : 4.w;
    final verticalPadding = (100.h > 800) ? 2.5.h : 2.h;

    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 2.h),
              const _SignUpLogoContent(),
              SizedBox(height: (100.h > 800) ? 4.h : 3.h),
              _LoginContainerContent(bloc: bloc),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _SignUpLogoContent extends StatelessWidget {
  const _SignUpLogoContent();

  @override
  Widget build(BuildContext context) {
    final logoHeight = (100.h > 800)
        ? 9.h
        : (100.h > 600)
            ? 7.h
            : 6.h;
    final textSize = (100.w > 600)
        ? 12.sp
        : (100.w > 400)
            ? 14.sp
            : 15.sp;
    final verticalSpacing = (100.h > 800) ? 2.5.h : 2.h;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalSpacing),
      child: Column(
        children: [
          SvgPicture.asset(
            Images.expressECGLogo,
            height: logoHeight,
          ),
          SizedBox(height: (100.h > 800) ? 2.h : 1.5.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: Text(
              AppLocalization.currentLocalization().ecgServiceAtYourDoorStep,
              textAlign: TextAlign.center,
              style: AppFontTextStyles.buttonTextStyle().copyWith(
                fontSize: textSize,
                color: AppColors.white,
                height: 1.4,
              ),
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
    final maxWidth = (100.w > 600) ? 500.0 : 90.w;
    final borderRadius = (100.w > 600) ? 4.h : 3.h;
    final horizontalPadding = (100.w > 600) ? 6.w : 5.w;
    final verticalPadding = (100.h > 800) ? 3.h : 2.5.h;

    return Container(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      decoration: ShapeDecoration(
        color: AppColors.shapeDecorationContainerColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const _LoginSectionTitle(),
            SizedBox(height: (100.h > 800) ? 3.5.h : 3.h),
            _LoginTextField(bloc: bloc),
            SizedBox(height: (100.h > 800) ? 2.h : 1.5.h),
            _LoginButton(
              isLoading: bloc.state.isButtonLoading,
              onTap: () => bloc.add(LoginButtonTapEvent()),
            ),
            _SignUpButton(onTap: () => bloc.add(SignUpButtonTapEvent())),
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
    final titleSize = (100.w > 600)
        ? 14.sp
        : (100.w > 400)
            ? 14.sp
            : 15.sp;

    return Text(
      AppLocalization.currentLocalization().login,
      style: AppFontTextStyles.textStyleBold().copyWith(
        fontSize: titleSize,
        color: AppColors.loginPageLoginTextColor,
      ),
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
    final verticalPadding = (100.h > 800) ? 1.2.h : 1.h;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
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
    final maxWidth = (100.w > 600) ? 400.0 : double.infinity;

    return Container(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      width: double.infinity,
      child: AppElevatedButton(
        title: AppLocalization.currentLocalization().login,
        isLoading: isLoading,
        onTap: onTap,
      ),
    );
  }
}

class _SignUpButton extends StatelessWidget {
  final Function() onTap;

  const _SignUpButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final maxWidth = (100.w > 600) ? 400.0 : double.infinity;

    return Container(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      child: AppTextButton(
        title: AppLocalization.currentLocalization().signUp,
        onTap: onTap,
        isShowUnderLine: true,
      ),
    );
  }
}
