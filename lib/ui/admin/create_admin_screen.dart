import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/context_extensions.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';

import '../../bloc/admin/create_admin_bloc.dart';
import '../../bloc/admin/create_admin_data.dart';
import '../../core/constants.dart';
import '../../core/utils/colors.dart';
import '../../core/utils/images.dart';
import '../../core/utils/routes.dart';
import '../../core/utils/styles.dart';
import '../../core/utils/toast.dart';
import '../../localization/app_localization.dart';
import '../common/app_text_field.dart';
import '../common/app_toast.dart';
import '../common/buttons/elevated_button.dart';
import '../login/login_screen.dart';

class CreateAdminScreen extends StatefulWidget {
  const CreateAdminScreen({super.key});

  @override
  State<CreateAdminScreen> createState() => _CreateAdminScreenState();
}

class _CreateAdminScreenState
    extends BaseState<CreateAdminBloc, CreateAdminScreen> {
  @override
  void onViewEvent(ViewAction event) {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        final msg = event as DisplayMessage;
        if (msg.type == DisplayMessageType.toast) {
          showToast(AppToast(message: msg.message!), context);
        }
      case const (NavigateScreen):
        _handleNavigation(event as NavigateScreen);
    }
  }

  void _handleNavigation(NavigateScreen screen) {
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
      body: SafeArea(
        child: BlocProvider<CreateAdminBloc>(
          create: (_) => bloc,
          child: BlocBuilder<CreateAdminBloc, CreateAdminData>(
            builder: (_, __) => _CreateAdminBody(bloc: bloc),
          ),
        ),
      ),
    );
  }
}

class _CreateAdminBody extends StatelessWidget {
  final CreateAdminBloc bloc;

  const _CreateAdminBody({required this.bloc});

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
              const _HeaderSection(),
              SizedBox(height: (100.h > 800) ? 4.h : 3.h),
              _CreateAdminCard(bloc: bloc),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalization.currentLocalization();
    final logoHeight = (100.h > 800)
        ? 8.h
        : (100.h > 600)
            ? 6.h
            : 5.h;

    return Column(
      children: [
        SvgPicture.asset(Images.expressECGLogo, height: logoHeight),
        SizedBox(height: (100.h > 800) ? 2.h : 1.5.h),
        Container(
          padding: EdgeInsets.all(1.5.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.admin_panel_settings_rounded,
            color: Colors.white,
            size: 20.sp,
          ),
        ),
        SizedBox(height: 1.2.h),
        Text(
          loc.firstTimeSetup,
          style: TextStyle(
            color: Colors.white,
            fontSize: (100.w > 400) ? 14.sp : 15.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 0.5.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Text(
            loc.createAdminAccountToGetStarted,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10.sp,
            ),
          ),
        ),
      ],
    );
  }
}

class _CreateAdminCard extends StatelessWidget {
  final CreateAdminBloc bloc;

  const _CreateAdminCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalization.currentLocalization();
    final maxWidth = (100.w > 600) ? 500.0 : 90.w;
    final borderRadius = (100.w > 600) ? 4.h : 3.h;
    final horizontalPadding = (100.w > 600) ? 6.w : 5.w;
    final verticalPadding = (100.h > 800) ? 3.5.h : 3.h;
    final titleSize = (100.w > 400) ? 13.sp : 14.sp;

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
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
            Text(
              loc.createAdminAccount,
              style: AppFontTextStyles.textStyleBold().copyWith(
                fontSize: titleSize,
                color: AppColors.loginPageLoginTextColor,
              ),
            ),
            SizedBox(height: (100.h > 800) ? 3.h : 2.5.h),
            _FieldRow(
              controller: bloc.state.usernameController,
              label: loc.adminUsername,
              errorText: bloc.state.usernameError,
              obscure: false,
              showToggle: false,
              textInputAction: TextInputAction.next,
              onChanged: (t) => bloc.add(CreateAdminFieldChangedEvent(
                field: CreateAdminField.username,
                text: t,
              )),
            ),
            SizedBox(height: (100.h > 800) ? 1.5.h : 1.2.h),
            _FieldRow(
              controller: bloc.state.passwordController,
              label: loc.password,
              errorText: bloc.state.passwordError,
              obscure: true,
              showToggle: false,
              textInputAction: TextInputAction.next,
              onChanged: (t) => bloc.add(CreateAdminFieldChangedEvent(
                field: CreateAdminField.password,
                text: t,
              )),
            ),
            SizedBox(height: (100.h > 800) ? 1.5.h : 1.2.h),
            _FieldRow(
              controller: bloc.state.confirmPasswordController,
              label: loc.confirmPassword,
              errorText: bloc.state.confirmPasswordError,
              obscure: true,
              showToggle: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => bloc.add(CreateAdminSubmitEvent()),
              onChanged: (t) => bloc.add(CreateAdminFieldChangedEvent(
                field: CreateAdminField.confirmPassword,
                text: t,
              )),
            ),
            SizedBox(height: (100.h > 800) ? 2.5.h : 2.h),
            Container(
              constraints: BoxConstraints(
                maxWidth: (100.w > 600) ? 400.0 : double.infinity,
              ),
              width: double.infinity,
              child: AppElevatedButton(
                title: loc.createAdmin,
                isLoading: bloc.state.isLoading,
                onTap: () => bloc.add(CreateAdminSubmitEvent()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String errorText;
  final bool obscure;
  final bool showToggle;
  final TextInputAction textInputAction;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;

  const _FieldRow({
    required this.controller,
    required this.label,
    required this.errorText,
    required this.obscure,
    required this.showToggle,
    required this.textInputAction,
    required this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      backgroundColor: AppColors.white,
      filled: true,
      isMandatory: true,
      labelText: label,
      errorText: errorText,
      obscureText: obscure,
      suffixIconType: null,
      textEditingController: controller,
      textInputAction: textInputAction,
      onTapOutside: () => navigatorKey.currentContext?.hideKeyboard(),
      onSubmitted: onSubmitted,
      textChanged: onChanged,
    );
  }
}
