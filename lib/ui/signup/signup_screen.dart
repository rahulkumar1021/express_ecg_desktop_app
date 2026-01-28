import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/context_extensions.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';

import '../../bloc/signup/signup_bloc.dart';
import '../../bloc/signup/signup_data.dart';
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
  final SignUpBloc bloc;

  const _MainContent({required this.bloc});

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
              _SignUpContainerContent(bloc: bloc),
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

class _SignUpContainerContent extends StatelessWidget {
  final SignUpBloc bloc;

  const _SignUpContainerContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final maxWidth = (100.w > 600) ? 500.0 : 90.w;
    final borderRadius = (100.w > 600) ? 4.h : 3.h;
    final horizontalPadding = (100.w > 600) ? 6.w : 5.w;
    final verticalPadding = (100.h > 800) ? 3.5.h : 3.h;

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
            const _SignUpSectionTitle(),
            SizedBox(height: (100.h > 800) ? 3.5.h : 3.h),
            _SignUpTextField(bloc: bloc),
            SizedBox(height: (100.h > 800) ? 2.5.h : 2.h),
            _SignUpButton(
              onTap: () => bloc.add(SignUpTapEvent()),
              isLoading: bloc.state.isLoginButtonLoading ?? false,
            ),
          ],
        ),
      ),
    );
  }
}

class _SignUpSectionTitle extends StatelessWidget {
  const _SignUpSectionTitle();

  @override
  Widget build(BuildContext context) {
    final titleSize = (100.w > 600)
        ? 14.sp
        : (100.w > 400)
            ? 14.sp
            : 15.sp;

    return Text(
      AppLocalization.currentLocalization().signUp,
      style: AppFontTextStyles.textStyleBold().copyWith(
        fontSize: titleSize,
        color: AppColors.loginPageLoginTextColor,
      ),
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
    final verticalPadding = (100.h > 800) ? 1.2.h : 1.h;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: AppTextField(
        backgroundColor: AppColors.white,
        filled: true,
        errorText: bloc.getErrorText(loginTextFieldEnum),
        isMandatory: true,
        labelText: loginTextFieldEnum.title,
        onSubmitted: (_) => isPasswordText ? bloc.add(SignUpTapEvent()) : null,
        textEditingController: bloc.getTextController(
          loginTextFieldEnum: loginTextFieldEnum,
        ),
        textInputAction:
            !isPasswordText ? TextInputAction.next : TextInputAction.done,
        onTapOutside: () => navigatorKey.currentContext?.hideKeyboard(),
        suffixIconType:
            isPasswordText ? TextFieldSuffixIconType.showObscureText : null,
        obscureText: isPasswordText,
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

class _SignUpButton extends StatelessWidget {
  final Function() onTap;
  final bool isLoading;

  const _SignUpButton({
    required this.onTap,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = (100.w > 600) ? 400.0 : double.infinity;

    return Container(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      width: double.infinity,
      child: AppElevatedButton(
        title: AppLocalization.currentLocalization().signUp,
        hasBorder: true,
        onTap: onTap,
        isLoading: isLoading,
      ),
    );
  }
}
