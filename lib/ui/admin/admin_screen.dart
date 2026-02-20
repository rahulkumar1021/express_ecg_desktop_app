import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:sizer/sizer.dart';

import '../../bloc/admin/admin_bloc.dart';
import '../../bloc/admin/admin_data.dart';
import '../../core/constants.dart';
import '../../core/utils/colors.dart';
import '../../core/utils/routes.dart';
import '../../core/utils/styles.dart';
import '../../core/utils/toast.dart';
import '../../service/hive/hive_service.dart';
import '../common/app_toast.dart';
import '../common/buttons/elevated_button.dart';
import '../common/common_app_bar.dart';
import '../full_screen_error/full_screen_error.dart';
import '../login/login_screen.dart';
import '../signup/signup_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends BaseState<AdminBloc, AdminScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(LoadUsersEvent());
  }

  @override
  void onViewEvent(ViewAction event) {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        _handleMessage(event as DisplayMessage);
      case const (NavigateScreen):
        _handleNavigation(event as NavigateScreen);
    }
  }

  void _handleMessage(DisplayMessage displayMessage) {
    if (displayMessage.type == DisplayMessageType.toast) {
      showToast(AppToast(message: displayMessage.message!), context);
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
      appBar: CommonAppBar(
        leading: IconButton(
          icon: Transform.flip(
              flipX: true,
              child: const Icon(Icons.login, color: AppColors.primaryBlue1)),
          tooltip: 'Login',
          onPressed: () => bloc.add(AdminSignOutEvent()),
        ),
        title:
            'Admin — ${bloc.adminUsername.isNotEmpty ? bloc.adminUsername : 'Dashboard'}',
        actions: [
          AppElevatedButton(
            width: 90,
            title: 'Admin',
            suffixWidget: const Icon(Icons.key, color: AppColors.white),
            onTap: () => _showChangeAdminPasswordDialog(context, bloc),
          ),
          SizedBox(width: 1.h),
        ],
      ),
      body: SafeArea(
        child: BlocProvider<AdminBloc>(
          create: (_) => bloc,
          child: BlocBuilder<AdminBloc, AdminData>(
            builder: (_, __) => _AdminBody(bloc: bloc),
          ),
        ),
      ),
    );
  }
}

void _showChangeAdminPasswordDialog(BuildContext context, AdminBloc bloc) {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isCurrentPasswordVerified = false;
  String currentPasswordError = '';

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
          title: const Text('Change Admin Password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Current Password ─────────────────────────────
                TextFormField(
                  controller: currentController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Current Password',
                    border: const OutlineInputBorder(),
                    errorText: currentPasswordError.isEmpty
                        ? null
                        : currentPasswordError,
                    suffixIcon: isCurrentPasswordVerified
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                  ),
                  onChanged: (value) {
                    // Reset verification when user edits current password
                    setDialogState(() {
                      isCurrentPasswordVerified = false;
                      currentPasswordError = '';
                      newController.clear();
                      confirmController.clear();
                    });
                  },
                ),
                SizedBox(height: 1.2.h),

                // ── Verify Button ────────────────────────────────
                if (!isCurrentPasswordVerified)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        final current = currentController.text;
                        if (current.isEmpty) {
                          setDialogState(() {
                            currentPasswordError =
                                'Enter your current password';
                          });
                          return;
                        }
                        final isValid =
                            bloc.hiveService.validateAdminPassword(current);
                        setDialogState(() {
                          isCurrentPasswordVerified = isValid;
                          currentPasswordError =
                              isValid ? '' : 'Current password is incorrect';
                        });
                      },
                      child: const Text('Verify Current Password'),
                    ),
                  ),

                SizedBox(height: 1.5.h),

                // ── New Password (disabled until verified) ───────
                TextFormField(
                  controller: newController,
                  obscureText: true,
                  enabled: isCurrentPasswordVerified,
                  decoration: InputDecoration(
                    labelText: 'New Password',
                    border: const OutlineInputBorder(),
                    filled: !isCurrentPasswordVerified,
                    fillColor: Colors.grey.shade100,
                  ),
                  validator: (v) {
                    if (!isCurrentPasswordVerified) return null;
                    if (v == null || v.isEmpty) return 'Enter new password';
                    if (v.length < 6) return 'Min 6 characters';
                    if (v == currentController.text)
                      return 'New password must differ from current';
                    return null;
                  },
                ),
                SizedBox(height: 1.5.h),

                // ── Confirm Password (disabled until verified) ───
                TextFormField(
                  controller: confirmController,
                  obscureText: true,
                  enabled: isCurrentPasswordVerified,
                  decoration: InputDecoration(
                    labelText: 'Confirm New Password',
                    border: const OutlineInputBorder(),
                    filled: !isCurrentPasswordVerified,
                    fillColor: Colors.grey.shade100,
                  ),
                  validator: (v) {
                    if (!isCurrentPasswordVerified) return null;
                    if (v != newController.text)
                      return 'Passwords do not match';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              // Only active after current password is verified
              onPressed: isCurrentPasswordVerified
                  ? () {
                      if (formKey.currentState!.validate()) {
                        Navigator.of(context).pop();
                        bloc.add(ChangeAdminPasswordEvent(
                          currentPassword: currentController.text,
                          newPassword: newController.text,
                        ));
                      }
                    }
                  : null,
              child: Text(
                'Update',
                style: TextStyle(
                  color: isCurrentPasswordVerified
                      ? AppColors.primaryBlue1
                      : Colors.grey,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _AdminBody extends StatelessWidget {
  final AdminBloc bloc;

  const _AdminBody({required this.bloc});

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      case ScreenState.content:
        return _AdminContent(bloc: bloc);
      default:
        return FullScreenError(
          message: bloc.state.errorMessage ?? 'An error occurred',
          onRetryTap: () => bloc.add(LoadUsersEvent()),
        );
    }
  }
}

class _AdminContent extends StatelessWidget {
  final AdminBloc bloc;

  const _AdminContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = (100.w > 600) ? 5.w : 4.w;
    final users = bloc.state.users;
    final userCount = users.length;
    final isAtLimit = userCount >= kMaxUserLimit;

    return Column(
      children: [
        _AdminHeaderCard(
          userCount: userCount,
          maxUsers: kMaxUserLimit,
          isAtLimit: isAtLimit,
          isLoading: bloc.state.isLoading,
          onCreateTap: () async => navigatorKey.currentContext?.push(
            settings: const RouteSettings(name: AppRoutes.signUpScreen),
            builder: (_) => const SignUpScreen(),
          ),
        ),
        Expanded(
          child: users.isEmpty
              ? _EmptyUsersView()
              : ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 2.h,
                  ),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return _UserTile(
                      bloc: bloc,
                      email: user.email ?? '',
                      password: user.password ?? '',
                      onDelete: () =>
                          _confirmDelete(context, user.email ?? '', bloc),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, String email, AdminBloc bloc) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
        title: const Text('Delete User'),
        content: Text(
          'Are you sure you want to delete "$email"?\nThis cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              bloc.add(DeleteUserEvent(email: email));
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AdminHeaderCard extends StatelessWidget {
  final int userCount;
  final int maxUsers;
  final bool isAtLimit;
  final bool isLoading;
  final VoidCallback onCreateTap;

  const _AdminHeaderCard({
    required this.userCount,
    required this.maxUsers,
    required this.isAtLimit,
    required this.isLoading,
    required this.onCreateTap,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = (100.w > 600) ? 5.w : 4.w;
    final maxWidth = (100.w > 600) ? 600.0 : double.infinity;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 2.h,
      ),
      child: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          decoration: ShapeDecoration(
            color: AppColors.shapeDecorationContainerColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(3.h),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.5.h),
            child: Column(
              children: [
                Text(
                  'User Management',
                  style: AppFontTextStyles.textStyleBold().copyWith(
                    fontSize: (100.w > 400) ? 14.sp : 15.sp,
                    color: AppColors.loginPageLoginTextColor,
                  ),
                ),
                SizedBox(height: 0.5.h),
                _CapacityBadge(userCount: userCount, maxUsers: maxUsers),
                SizedBox(height: 0.5.h),
                if (isAtLimit) ...[
                  SizedBox(height: 1.5.h),
                  Container(
                    width: double.infinity,
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(1.h),
                      border: Border.all(color: Colors.orange.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: Colors.orange.shade700, size: 14.sp),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            'User limit reached ($maxUsers/$maxUsers). '
                            'Delete a user before creating a new one.',
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontSize: 9.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 1.5.h),
                SizedBox(
                  width: double.infinity,
                  child: AppElevatedButton(
                    title: 'Create New User',
                    isLoading: false,
                    onTap: isAtLimit ? null : onCreateTap,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CapacityBadge extends StatelessWidget {
  final int userCount;
  final int maxUsers;

  const _CapacityBadge({required this.userCount, required this.maxUsers});

  @override
  Widget build(BuildContext context) {
    final isAtLimit = userCount >= maxUsers;
    final color = isAtLimit ? Colors.red : AppColors.primaryBlue1;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.6.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(2.h),
        border: Border.all(color: color),
      ),
      child: Text(
        '$userCount / $maxUsers',
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final String email;
  final String password;
  final VoidCallback onDelete;
  final AdminBloc bloc;

  const _UserTile({
    required this.email,
    required this.password,
    required this.onDelete,
    required this.bloc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(1.5.h),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryBlue1.withOpacity(0.15),
          child: const Icon(Icons.person, color: AppColors.primaryBlue1),
        ),
        title: Text(
          email,
          style: AppFontTextStyles.textStyleBold().copyWith(
            fontSize: 11.sp,
            color: Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          password,
          style: AppFontTextStyles.textStyleBold().copyWith(
            fontSize: 11.sp,
            color: Colors.black87,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit_outlined,
                  color: AppColors.black, size: 15.sp),
              tooltip: 'Change password',
              onPressed: () => _showChangePasswordDialog(context),
            ),
            SizedBox(width: 1.5.h),
            IconButton(
              icon: Icon(Icons.delete_outline,
                  color: AppColors.red, size: 15.sp),
              tooltip: 'Delete user',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final controller = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.h)),
        title: Text('Change Password for\n"$email"'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: controller,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter a password';
                  if (v.trim().length < 3) return 'Min 6 characters';
                  return null;
                },
              ),
              SizedBox(height: 1.5.h),
              TextFormField(
                controller: confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v != controller.text) return 'Passwords do not match';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop();
                bloc.add(UpdateUserPasswordEvent(
                  email: email,
                  newPassword: controller.text.trim(),
                ));
              }
            },
            child: const Text('Update',
                style: TextStyle(color: AppColors.primaryBlue1)),
          ),
        ],
      ),
    );
  }
}

class _EmptyUsersView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline, size: 28.sp, color: Colors.white54),
          SizedBox(height: 2.h),
          Text(
            'No users yet.\nTap "Create New User" to add one.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}
