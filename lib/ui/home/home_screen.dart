import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:sizer/sizer.dart';

import '../../bloc/home/home_bloc.dart';
import '../../bloc/home/home_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../common/app_inkwell.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../common/common_app_bar.dart';
import '../common/confirmation_alert_dialog.dart';
import '../common/svg_icon.dart';
import '../full_screen_error/full_screen_error.dart';
import '../patient_registration/patient_registration_screen.dart';
import '../registered_patient/registered_patient_screen.dart';
import '../reported_patient/reported_patient_screen.dart';
import '../webview/webview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeBloc, HomeScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitHomeEvent());
  }

  @override
  void onViewEvent(ViewAction event) async {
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
        context.showToast(AppToast(message: message ?? ''));
      default:
        break;
    }
  }

  void _buildHandleActionEvent(NavigateScreen screen) {
    switch (screen.target) {
      case AppRoutes.poweredBy:
        _navigateScreen(
            target: screen.target,
            screenName: const WebViewScreen(
                webViewType: WebViewType.poweredBy, videoURL: ''));
      case AppRoutes.registerPatientScreen:
        _navigateScreen(
            target: screen.target,
            screenName: const PatientRegistrationScreen());
      case AppRoutes.captureECGScreen:
        _navigateScreen(
            target: screen.target, screenName: const RegisteredPatientScreen());
      case AppRoutes.patientsReportsScreen:
        _navigateScreen(
            target: screen.target, screenName: const ReportedPatientScreen());
      case AppRoutes.logoutConfirmationDialog:
        _presentSignOutConfirmationDialog();
    }
  }

  Future<void> _presentSignOutConfirmationDialog() async {
    await showDialog(
      context: context,
      builder: (BuildContext context) => ConfirmationAlertDialog(
        message:
            AppLocalization.currentLocalization().areYouSureYouWantToLogOut,
        positiveButtonTitle: AppLocalization.currentLocalization().yes,
        negativeButtonTitle: AppLocalization.currentLocalization().no,
        onPositiveTap: () => bloc.add(LogoutEvent()),
      ),
    );
  }

  void _navigateScreen({required screenName, required String target}) async =>
      navigatorKey.currentContext?.push(
          settings: RouteSettings(name: target),
          builder: (context) => screenName);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocProvider<HomeBloc>(
          create: (_) => bloc,
          child: BlocBuilder<HomeBloc, HomeData>(
              builder: (_, __) { return Scaffold(
                    backgroundColor: AppColors.greyShade,
                    appBar: CommonAppBar(
                      backgroundColor: AppColors.primaryBlue1,
                      title: AppLocalization.currentLocalization().expressECG,
                      titleStyle: AppFontTextStyles.appbarTextStyle()
                          .copyWith(color: AppColors.white),
                      hideLeading: true,
                      actions: [
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 30.w),
                            child: Container(
                              margin: EdgeInsets.only(right: 1.w),
                              padding: EdgeInsets.symmetric(
                                horizontal: 2.w,
                                vertical: 0.5.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(2.h),
                                border: Border.all(
                                  color: AppColors.white.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.person_rounded,
                                      color: AppColors.white, size: 2.h),
                                  SizedBox(width: 1.w),
                                  Flexible(
                                    child: Text(
                                      bloc.state.loggedInEmail ?? '',
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: AppFontTextStyles.textStyleMedium()
                                          .copyWith(
                                        color: AppColors.white,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.logout,
                              color: Colors.white, size: 3.h),
                          onPressed: () => bloc.add(LogoutConfirmationEvent()),
                        ),
                      ],
                    ),
                    body: _MainContent(bloc: bloc),
                  );})),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final HomeBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const AppLoader();
      case ScreenState.content:
        return _ResponsiveHomeContent(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage ?? '', onRetryTap: () {});
    }
  }
}

class _ResponsiveHomeContent extends StatelessWidget {
  final HomeBloc bloc;

  const _ResponsiveHomeContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final isDesktop = width > 600;
        final isLandscape = width > height;

        return Container(
          color: AppColors.greyShade,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(2.h),
              child: Column(
                children: [
                  _buildMainContent(
                    isDesktop: isDesktop,
                    isLandscape: isLandscape,
                    width: width,
                    height: height,
                  ),
                  SizedBox(height: 1.h),
                  _SupportSection(bloc: bloc),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainContent({
    required bool isDesktop,
    required bool isLandscape,
    required double width,
    required double height,
  }) {
    if (isDesktop || isLandscape) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 2,
              child: _HomeImageItem(bloc: bloc),
            ),
            SizedBox(width: 2.h),
            Expanded(
              flex: 1,
              child: _ActionCardsSection(
                bloc: bloc,
                isVerticalLayout: true,
              ),
            ),
          ],
        ),
      );
    } else {
      return Column(
        children: [
          _HomeImageItem(bloc: bloc),
          SizedBox(height: 2.h),
          _ActionCardsSection(
            bloc: bloc,
            isVerticalLayout: false,
          ),
        ],
      );
    }
  }
}

class _HomeImageItem extends StatelessWidget {
  final HomeBloc bloc;

  const _HomeImageItem({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      onTap: () => bloc.add(ImageTappedEvent()),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2.h),
        child: Image.asset(
          Images.ecgImage,
          fit: BoxFit.cover,
          width: double.infinity,
        ),
      ),
    );
  }
}

class _ActionCardsSection extends StatelessWidget {
  final HomeBloc bloc;
  final bool isVerticalLayout;

  const _ActionCardsSection({
    required this.bloc,
    required this.isVerticalLayout,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      _ActionCard(
        title: HomeScreenContainer.registration.homeContainerTitleText,
        subtitle: AppLocalization.currentLocalization()
            .quickAndEasyPatientRegistration,
        icon: Images.rightArrow,
        gradient: [AppColors.primaryBlue2, AppColors.primaryBlue1],
        onTap: () => bloc.add(HomeContainerTapEvent(
            homeScreenContainerOption: HomeScreenContainer.registration)),
        isVerticalLayout: isVerticalLayout,
      ),
      _ActionCard(
        title: HomeScreenContainer.captureECG.homeContainerTitleText,
        subtitle: AppLocalization.currentLocalization().captureAndAnalyzeData,
        icon: Images.lightCaptureECGContainer,
        gradient: [AppColors.orange, AppColors.orange.withValues(alpha: 0.8)],
        onTap: () => bloc.add(HomeContainerTapEvent(
            homeScreenContainerOption: HomeScreenContainer.captureECG)),
        isVerticalLayout: isVerticalLayout,
      ),
      _ActionCard(
        title: HomeScreenContainer.patients.homeContainerTitleText,
        subtitle: AppLocalization.currentLocalization().viewPatientReports,
        icon: Images.lightPatientsContainer,
        gradient: [AppColors.primaryBlue2, AppColors.primaryBlue1],
        onTap: () => bloc.add(HomeContainerTapEvent(
            homeScreenContainerOption: HomeScreenContainer.patients)),
        isVerticalLayout: isVerticalLayout,
      ),
    ];

    if (isVerticalLayout) {
      return Column(
        children: [
          for (int i = 0; i < cards.length; i++) ...[
            Expanded(child: cards[i]),
            if (i < cards.length - 1) SizedBox(height: 1.h),
          ],
        ],
      );
    } else {
      return Column(
        children: cards
            .map((card) => Padding(
                  padding: EdgeInsets.only(bottom: 1.h),
                  child: card,
                ))
            .toList(),
      );
    }
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final List<Color> gradient;
  final VoidCallback onTap;
  final bool isVerticalLayout;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
    required this.isVerticalLayout,
  });

  @override
  Widget build(BuildContext context) {
    return _GradientCard(
      gradient: gradient,
      onTap: onTap,
      shadowColor: gradient.first.withValues(alpha: 0.3),
      isVerticalLayout: isVerticalLayout,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AppSvgIcon(
            icon,
            height: isVerticalLayout ? 3.h : 3.h,
            color: AppColors.white,
          ),
          SizedBox(height: isVerticalLayout ? 1.h : 1.5.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppFontTextStyles.textStyleBold().copyWith(
              fontSize: isVerticalLayout ? 12.sp : 14.sp,
              color: AppColors.white,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppFontTextStyles.textStyleMedium().copyWith(
              fontSize: isVerticalLayout ? 10.sp : 12.sp,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportSection extends StatelessWidget {
  final HomeBloc bloc;

  const _SupportSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.grey,
        borderRadius: BorderRadius.circular(2.h),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 0.5.h),
          ),
        ],
      ),
      child: Column(
        children: [
          _SupportHeader(),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 400) {
                return Column(
                  children: [
                    _SupportButton(
                      title:
                          '${SupportButton.technicalSupport.supportButtonText} : ${AppConstants.technicalSupportNumber}',
                      color: AppColors.primaryBlue2,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(0),
                        bottomRight: Radius.circular(0),
                      ),
                    ),
                    _SupportButton(
                      title:
                          '${SupportButton.customerSupport.supportButtonText} : ${AppConstants.customerSupportNumber}',
                      color: AppColors.primaryBlue1,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(2.h),
                        bottomRight: Radius.circular(2.h),
                      ),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _SupportButton(
                      title:
                          '${SupportButton.technicalSupport.supportButtonText} : ${AppConstants.technicalSupportNumber}',
                      color: AppColors.primaryBlue2,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(2.h),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _SupportButton(
                      title:
                          '${SupportButton.customerSupport.supportButtonText} : ${AppConstants.customerSupportNumber}',
                      color: AppColors.primaryBlue1,
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(2.h),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SupportHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalization.currentLocalization().twentyFourHourSupport,
                  style: AppFontTextStyles.textStyleBold().copyWith(
                    fontSize: 14.sp,
                    color: AppColors.regularTextColor,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  '${AppLocalization.currentLocalization().feelFreeToContactOur} ${AppLocalization.currentLocalization().supportTeamInNeed}',
                  style: AppFontTextStyles.textStyleMedium().copyWith(
                    fontSize: 12.sp,
                    color: AppColors.secondaryGrey3,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 2.h),
          Container(
            padding: EdgeInsets.all(2.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1.h),
            ),
            child: AppSvgIcon(
              Images.lightSupportTechnicalIcon,
              height: 8.h,
              color: AppColors.primaryBlue1,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportButton extends StatelessWidget {
  final String title;
  final Color color;
  final BorderRadius borderRadius;

  const _SupportButton({
    required this.title,
    required this.color,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 5.h,
      decoration: BoxDecoration(color: color, borderRadius: borderRadius),
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AppFontTextStyles.textStyleMedium().copyWith(
              color: AppColors.white,
              fontSize: 12.sp,
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientCard extends StatelessWidget {
  final List<Color> gradient;
  final VoidCallback onTap;
  final Widget child;
  final Color? shadowColor;
  final bool isVerticalLayout;

  const _GradientCard({
    required this.gradient,
    required this.onTap,
    required this.child,
    this.shadowColor,
    required this.isVerticalLayout,
  });

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          minHeight: isVerticalLayout ? 0 : 12.h,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(2.h),
          boxShadow: [
            BoxShadow(
              color: shadowColor ?? AppColors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: Offset(0, 0.5.h),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(2.h),
          child: child,
        ),
      ),
    );
  }
}
