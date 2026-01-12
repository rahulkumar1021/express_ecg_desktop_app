import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:gap/gap.dart';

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
    return Scaffold(
      backgroundColor: AppColors.greyShade,
      appBar: CommonAppBar(
        backgroundColor: AppColors.primaryBlue1,
        title: AppLocalization.currentLocalization().expressECG,
        titleStyle: AppFontTextStyles.appbarTextStyle()
            .copyWith(color: AppColors.white),
        hideLeading: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => bloc.add(LogoutConfirmationEvent()),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocProvider<HomeBloc>(
            create: (_) => bloc,
            child: BlocBuilder<HomeBloc, HomeData>(
                builder: (_, __) => _MainContent(bloc: bloc))),
      ),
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
        return _DesktopHomeContent(bloc: bloc);
      default:
        return FullScreenError(
            message: bloc.state.errorMessage ?? '', onRetryTap: () {});
    }
  }
}

class _DesktopHomeContent extends StatelessWidget {
  final HomeBloc bloc;

  const _DesktopHomeContent({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.greyShade,
      child: Padding(
        padding: const EdgeInsets.all(Dimens.spaceLarge),
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: _HomeImageItem(bloc: bloc),
                  ),
                  const Gap(Dimens.spaceLarge),
                  Expanded(
                    flex: 1,
                    child: _ActionCardsSection(bloc: bloc),
                  ),
                ],
              ),
            ),
            const Gap(Dimens.spaceLarge),
            _SupportSection(bloc: bloc),
          ],
        ),
      ),
    );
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
        borderRadius: BorderRadius.circular(Dimens.radiusXMedium),
        child: Image.asset(
          Images.ecgImage,
          fit: BoxFit.fitWidth,
        ),
      ),
    );
  }
}

class _ActionCardsSection extends StatelessWidget {
  final HomeBloc bloc;

  const _ActionCardsSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _ActionCard(
            title: HomeScreenContainer.registration.homeContainerTitleText,
            subtitle: AppLocalization.currentLocalization()
                .quickAndEasyPatientRegistration,
            icon: Images.rightArrow,
            gradient: [AppColors.primaryBlue2, AppColors.primaryBlue1],
            onTap: () => bloc.add(HomeContainerTapEvent(
                homeScreenContainerOption: HomeScreenContainer.registration)),
          ),
        ),
        const Gap(Dimens.spaceLarge),
        Expanded(
          child: _ActionCard(
            title: HomeScreenContainer.captureECG.homeContainerTitleText,
            subtitle: AppLocalization.currentLocalization().captureAndAnalyzeData,
            icon: Images.lightCaptureECGContainer,
            gradient: [
              AppColors.orange,
              AppColors.orange.withValues(alpha: 0.8)
            ],
            onTap: () => bloc.add(HomeContainerTapEvent(
                homeScreenContainerOption: HomeScreenContainer.captureECG)),
          ),
        ),
        const Gap(Dimens.spaceLarge),
        Expanded(
          child: _ActionCard(
            title: HomeScreenContainer.patients.homeContainerTitleText,
            subtitle: AppLocalization.currentLocalization().viewPatientReports,
            icon: Images.lightPatientsContainer,
            gradient: [AppColors.primaryBlue2, AppColors.primaryBlue1],
            onTap: () => bloc.add(HomeContainerTapEvent(
                homeScreenContainerOption: HomeScreenContainer.patients)),
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _GradientCard(
      gradient: gradient,
      onTap: onTap,
      shadowColor: gradient.first.withValues(alpha: 0.3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppSvgIcon(icon,
              height: Dimens.button2xLarge, color: AppColors.white),
          const Gap(Dimens.radiusXMedium),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppFontTextStyles.textStyleBold().copyWith(
                fontSize: Dimens.fontSizeEighteen, color: AppColors.white),
          ),
          const Gap(Dimens.space2xSmall),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppFontTextStyles.textStyleMedium()
                .copyWith(color: AppColors.white),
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
        borderRadius: BorderRadius.circular(Dimens.radiusXMedium),
        boxShadow: [
          BoxShadow(
              color: AppColors.black.withValues(alpha: 0.05),
              blurRadius: Dimens.space3xMedium,
              offset: const Offset(0, Dimens.space4xSmall)),
        ],
      ),
      child: Column(
        children: [
          _SupportHeader(),
          Row(
            children: [
              Expanded(
                child: _SupportButton(
                    title:
                    '${SupportButton.technicalSupport.supportButtonText} : ${AppConstants.technicalSupportNumber}',
                    color: AppColors.primaryBlue2,
                    borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(Dimens.radiusXMedium))),
              ),
              Expanded(
                child: _SupportButton(
                    title:
                    '${SupportButton.customerSupport.supportButtonText} : ${AppConstants.customerSupportNumber}',
                    color: AppColors.primaryBlue1,
                    borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(Dimens.radiusXMedium))),
              ),
            ],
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
      padding: const EdgeInsets.symmetric(
          horizontal: Dimens.container2xSmall, vertical: Dimens.space3xMedium),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalization.currentLocalization().twentyFourHourSupport,
                  style: AppFontTextStyles.textStyleBold().copyWith(
                      fontSize: Dimens.fontSizeTwentyFour,
                      color: AppColors.regularTextColor),
                ),
                const Gap(Dimens.space2xSmall),
                Text(
                  '${AppLocalization.currentLocalization().feelFreeToContactOur} ${AppLocalization.currentLocalization().supportTeamInNeed}',
                  style: AppFontTextStyles.textStyleMedium().copyWith(
                      fontSize: Dimens.fontSizeSixteen,
                      color: AppColors.secondaryGrey3,
                      height: Dimens.borderWidthMedium),
                ),
              ],
            ),
          ),
          const Gap(Dimens.spaceLarge),
          Container(
            padding: const EdgeInsets.all(Dimens.space3xMedium),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimens.radiusSmall),
            ),
            child: const AppSvgIcon(Images.lightSupportTechnicalIcon,
                height: Dimens.button5xLarge, color: AppColors.primaryBlue1),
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
      height: Dimens.containerHeight,
      decoration: BoxDecoration(color: color, borderRadius: borderRadius),
      child: Center(
        child: Text(
          title,
          style: AppFontTextStyles.textStyleMedium().copyWith(
              color: AppColors.white, fontSize: Dimens.fontSizeSixteen),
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

  const _GradientCard({
    required this.gradient,
    required this.onTap,
    required this.child,
    this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      onTap: onTap,
      child: Container(
        width: double.maxFinite,
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(Dimens.radiusXMedium),
          boxShadow: [
            BoxShadow(
              color: shadowColor ?? AppColors.black.withValues(alpha: 0.1),
              blurRadius: Dimens.space3xMedium,
              offset: const Offset(0, Dimens.space2xSmall),
            ),
          ],
        ),
        child: Padding(
            padding: const EdgeInsets.all(Dimens.space4xLarge), child: child),
      ),
    );
  }
}