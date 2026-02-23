import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/context_extensions.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sizer/sizer.dart';

import '../../bloc/admin/admin_auth_bloc.dart';
import '../../bloc/admin/admin_auth_data.dart';
import '../../core/constants.dart';
import '../../core/utils/colors.dart';
import '../../core/utils/images.dart';
import '../../core/utils/routes.dart';
import '../../core/utils/styles.dart';
import '../../core/utils/toast.dart';
import '../../localization/app_localization.dart';
import '../admin/admin_screen.dart';
import '../common/app_text_field.dart';
import '../common/app_toast.dart';
import '../common/buttons/elevated_button.dart';
import '../common/common_app_bar.dart';

class AdminAuthScreen extends StatefulWidget {
  const AdminAuthScreen({super.key});

  @override
  State<AdminAuthScreen> createState() => _AdminAuthScreenState();
}

class _AdminAuthScreenState extends BaseState<AdminAuthBloc, AdminAuthScreen> {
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
      case AppRoutes.adminScreen:
        navigatorKey.currentContext?.pushAndRemoveUntil(
          settings: RouteSettings(name: screen.target),
          builder: (_) => const AdminScreen(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue1,
      appBar: CommonAppBar(
          title: AppLocalization.currentLocalization().adminAccess),
      body: SafeArea(
        child: BlocProvider<AdminAuthBloc>(
          create: (_) => bloc,
          child: BlocBuilder<AdminAuthBloc, AdminAuthData>(
            builder: (_, __) => _AdminAuthBody(bloc: bloc),
          ),
        ),
      ),
    );
  }
}

class _AdminAuthBody extends StatelessWidget {
  final AdminAuthBloc bloc;

  const _AdminAuthBody({required this.bloc});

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
              const _AuthLogoSection(),
              SizedBox(height: (100.h > 800) ? 4.h : 3.h),
              _AuthCard(bloc: bloc),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthLogoSection extends StatelessWidget {
  const _AuthLogoSection();

  @override
  Widget build(BuildContext context) {
    final logoHeight = (92.h > 800)
        ? 9.h
        : (90.h > 600)
            ? 7.h
            : 6.h;

    return Column(
      children: [
        SvgPicture.asset(Images.expressECGLogo, height: logoHeight),
        SizedBox(height: (100.h > 800) ? 2.h : 1.5.h),
        Container(
          padding: EdgeInsets.all(1.w),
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
        SizedBox(height: 1.h),
        Text(
          AppLocalization.currentLocalization().adminPortal,
          style: TextStyle(
            color: Colors.white,
            fontSize: (100.w > 400) ? 13.sp : 14.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _AuthCard extends StatelessWidget {
  final AdminAuthBloc bloc;

  const _AuthCard({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final maxWidth = (100.w > 600) ? 500.0 : 90.w;
    final borderRadius = (100.w > 600) ? 4.h : 3.h;
    final horizontalPadding = (100.w > 600) ? 6.w : 5.w;
    final verticalPadding = (100.h > 800) ? 3.5.h : 3.h;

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
              AppLocalization.currentLocalization().enterAdminPassword,
              style: AppFontTextStyles.textStyleBold().copyWith(
                fontSize: (100.w > 400) ? 13.sp : 14.sp,
                color: AppColors.loginPageLoginTextColor,
              ),
            ),
            SizedBox(height: 0.8.h),
            Text(
              AppLocalization.currentLocalization().passwordEncrypted,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9.sp,
                color: Colors.grey.shade500,
              ),
            ),
            SizedBox(height: (100.h > 800) ? 2.h : 1.5.h),
            _PasswordField(bloc: bloc),
            SizedBox(height: (100.h > 800) ? 2.5.h : 2.h),
            _SubmitButton(
              isLoading: bloc.state.isLoading,
              onTap: () => bloc.add(AdminAuthSubmitEvent()),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final AdminAuthBloc bloc;

  const _PasswordField({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      backgroundColor: AppColors.white,
      filled: true,
      isMandatory: true,
      labelText: AppLocalization.currentLocalization().adminPassword,
      obscureText: true,
      suffixIconType: null,
      errorText: bloc.state.passwordError,
      textEditingController: bloc.state.passwordController,
      textInputAction: TextInputAction.done,
      onTapOutside: () => navigatorKey.currentContext?.hideKeyboard(),
      onSubmitted: (_) => bloc.add(AdminAuthSubmitEvent()),
      textChanged: (text) =>
          bloc.add(AdminAuthPasswordChangedEvent(text: text)),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const _SubmitButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final maxWidth = (100.w > 600) ? 400.0 : double.infinity;

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      width: double.infinity,
      child: AppElevatedButton(
        title: AppLocalization.currentLocalization().verify,
        isLoading: isLoading,
        onTap: onTap,
      ),
    );
  }
}
