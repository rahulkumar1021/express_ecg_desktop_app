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
    final loc = AppLocalization.currentLocalization();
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
          loc.adminPortal,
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
    final loc = AppLocalization.currentLocalization();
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
              loc.enterAdminPassword,
              style: AppFontTextStyles.textStyleBold().copyWith(
                fontSize: (100.w > 400) ? 13.sp : 14.sp,
                color: AppColors.loginPageLoginTextColor,
              ),
            ),
            SizedBox(height: 0.8.h),
            Text(
              loc.passwordEncrypted,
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
            SizedBox(height: 1.8.h),
            GestureDetector(
              onTap: () => _showForgotPasswordContactDialog(context, bloc),
              child: Text(
                loc.forgotPassword,
                style: TextStyle(
                  color: AppColors.primaryBlue1.withOpacity(0.75),
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primaryBlue1.withOpacity(0.75),
                ),
              ),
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
    final loc = AppLocalization.currentLocalization();
    return AppTextField(
      backgroundColor: AppColors.white,
      filled: true,
      isMandatory: true,
      labelText: loc.adminPassword,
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
    final loc = AppLocalization.currentLocalization();
    final maxWidth = (100.w > 600) ? 400.0 : double.infinity;

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      width: double.infinity,
      child: AppElevatedButton(
        title: loc.verify,
        isLoading: isLoading,
        onTap: onTap,
      ),
    );
  }
}

void _showForgotPasswordContactDialog(
    BuildContext context, AdminAuthBloc bloc) {
  final loc = AppLocalization.currentLocalization();
  bloc.add(AdminAuthResetForgotPasswordStateEvent());

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.5.h)),
      contentPadding: EdgeInsets.fromLTRB(2.w, 3.h, 2.w, 2.h),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue1.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.support_agent_rounded,
              color: AppColors.primaryBlue1,
              size: 22.sp,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            loc.forgotAdminPassword,
            textAlign: TextAlign.center,
            style: AppFontTextStyles.textStyleBold().copyWith(
              fontSize: 13.sp,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 1.2.h),
          Text(
            loc.forgotAdminPasswordDescription,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5.sp,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          SizedBox(height: 2.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(1.5.h),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.computer_rounded,
                    color: Colors.blue.shade700, size: 13.sp),
                SizedBox(width: 1.w),
                Text(
                  loc.contactTechnicalSupport,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.blue.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actionsPadding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 2.h),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 1.4.h),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(1.5.h)),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  loc.cancel,
                  style:
                  TextStyle(color: Colors.grey.shade600, fontSize: 10.5.sp),
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue1,
                  padding: EdgeInsets.symmetric(vertical: 1.4.h),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(1.5.h)),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  _showVerifySupportKeyDialog(context, bloc);
                },
                child: Text(
                  loc.verifySupportKey,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

void _showVerifySupportKeyDialog(BuildContext context, AdminAuthBloc bloc) {
  final loc = AppLocalization.currentLocalization();
  final keyController = TextEditingController();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: BlocConsumer<AdminAuthBloc, AdminAuthData>(
        listener: (ctx, state) {
          if (state.isSupportKeyVerified) {
            Navigator.of(ctx).pop();
            _showResetPasswordDialog(context, bloc);
          }
        },
        builder: (ctx, state) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2.5.h)),
          contentPadding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, 2.h),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      bloc.add(AdminAuthResetForgotPasswordStateEvent());
                      Navigator.of(ctx).pop();
                      _showForgotPasswordContactDialog(context, bloc);
                    },
                    child: Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.grey.shade600, size: 12.sp),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    loc.verifySupportKey,
                    style: AppFontTextStyles.textStyleBold().copyWith(
                      fontSize: 12.sp,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.5.h),
              Divider(color: Colors.grey.shade200),
              SizedBox(height: 1.5.h),
              Text(
                loc.verifySupportKeyDialogDescription,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.sp,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 2.h),
              TextField(
                controller: keyController,
                obscureText: true,
                onChanged: (_) => bloc.add(AdminAuthSupportKeyChangedEvent()),
                decoration: InputDecoration(
                  labelText: loc.anyDeskSecretKey,
                  labelStyle: TextStyle(fontSize: 10.sp),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.5.h),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.5.h),
                    borderSide: const BorderSide(
                        color: AppColors.primaryBlue1, width: 2),
                  ),
                  errorText: state.supportKeyError.isEmpty
                      ? null
                      : state.supportKeyError,
                  errorStyle: TextStyle(fontSize: 8.5.sp),
                  errorMaxLines: 2,
                  prefixIcon: Icon(Icons.vpn_key_rounded,
                      color: AppColors.primaryBlue1, size: 13.sp),
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                ),
              ),
              SizedBox(height: 0.8.h),
              Row(
                children: [
                  Icon(Icons.lock_outline,
                      size: 9.sp, color: Colors.grey.shade400),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Text(
                      loc.secretKeyNeverDisplayed,
                      style: TextStyle(
                          fontSize: 8.sp, color: Colors.grey.shade400),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actionsPadding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 2.h),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.4.h),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1.5.h)),
                    ),
                    onPressed: state.isLoading
                        ? null
                        : () {
                      bloc.add(AdminAuthResetForgotPasswordStateEvent());
                      Navigator.of(ctx).pop();
                    },
                    child: Text(
                      loc.cancel,
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 10.5.sp),
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue1,
                      padding: EdgeInsets.symmetric(vertical: 1.4.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1.5.h)),
                      elevation: 0,
                    ),
                    onPressed: state.isLoading
                        ? null
                        : () {
                      bloc.add(AdminAuthVerifySupportKeyEvent(
                          key: keyController.text.trim()));
                    },
                    child: state.isLoading
                        ? SizedBox(
                      height: 2.h,
                      width: 2.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      loc.verifyKey,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void _showResetPasswordDialog(BuildContext context, AdminAuthBloc bloc) {
  final loc = AppLocalization.currentLocalization();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: BlocConsumer<AdminAuthBloc, AdminAuthData>(
        listenWhen: (prev, curr) =>
        prev.isResettingPassword && !curr.isResettingPassword,
        listener: (ctx, _) => Navigator.of(ctx).pop(),
        builder: (ctx, state) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2.5.h)),
          contentPadding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, 2.h),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(2.5.w),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.green.shade200, width: 1.5),
                ),
                child: Icon(Icons.verified_rounded,
                    color: Colors.green.shade600, size: 18.sp),
              ),
              SizedBox(height: 1.5.h),
              Text(
                loc.identityVerified,
                style: AppFontTextStyles.textStyleBold().copyWith(
                  fontSize: 12.sp,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 0.6.h),
              Text(
                loc.identityVerifiedDescription,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.sp,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 2.h),
              Divider(color: Colors.grey.shade200),
              SizedBox(height: 2.h),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                onChanged: (_) => bloc.add(AdminAuthSupportKeyChangedEvent()),
                decoration: InputDecoration(
                  labelText: loc.newPassword,
                  labelStyle: TextStyle(fontSize: 10.sp),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(1.5.h)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.5.h),
                    borderSide: const BorderSide(
                        color: AppColors.primaryBlue1, width: 2),
                  ),
                  errorText: state.supportKeyError.isEmpty
                      ? null
                      : state.supportKeyError,
                  errorStyle: TextStyle(fontSize: 8.5.sp),
                  errorMaxLines: 2,
                  prefixIcon: Icon(Icons.lock_outline,
                      color: AppColors.primaryBlue1, size: 13.sp),
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                ),
              ),
              SizedBox(height: 1.5.h),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                onChanged: (_) => bloc.add(AdminAuthSupportKeyChangedEvent()),
                decoration: InputDecoration(
                  labelText: loc.confirmNewPassword,
                  labelStyle: TextStyle(fontSize: 10.sp),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(1.5.h)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.5.h),
                    borderSide: const BorderSide(
                        color: AppColors.primaryBlue1, width: 2),
                  ),
                  prefixIcon: Icon(Icons.lock_reset_rounded,
                      color: AppColors.primaryBlue1, size: 13.sp),
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                ),
              ),
            ],
          ),
          actionsPadding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 2.h),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.4.h),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1.5.h)),
                    ),
                    onPressed: state.isResettingPassword
                        ? null
                        : () {
                      bloc.add(AdminAuthResetForgotPasswordStateEvent());
                      Navigator.of(ctx).pop();
                    },
                    child: Text(
                      loc.cancel,
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 10.5.sp),
                    ),
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      padding: EdgeInsets.symmetric(vertical: 1.4.h),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(1.5.h)),
                      elevation: 0,
                    ),
                    onPressed: state.isResettingPassword
                        ? null
                        : () {
                      bloc.add(AdminAuthResetPasswordEvent(
                        newPassword: newPasswordController.text,
                        confirmPassword: confirmPasswordController.text,
                      ));
                    },
                    child: state.isResettingPassword
                        ? SizedBox(
                      height: 2.h,
                      width: 2.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      loc.resetPassword,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}