import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:loop_page_view/loop_page_view.dart';

import '../../bloc/home/home_bloc.dart';
import '../../bloc/home/home_contract.dart';
import '../../core/constants.dart';
import '../../core/utils/transition_duration.dart';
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
        _navigateScreen(target: screen.target, screenName: const ReportedPatientScreen());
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

  void _navigateScreen({required screenName, required String target}) async {
    bloc.add(TimerDisposeEvent());
    await navigatorKey.currentContext?.push(
        settings: RouteSettings(name: target),
        builder: (context) => screenName);
    bloc.add(TimerStartEvent());
  }

  void dependOnInheritedWidgetOfExactType() {
    bloc.add(DisposeEvent());
    super.dispose();
  }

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
            onPressed: () =>
              bloc.add(LogoutConfirmationEvent()),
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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      color: AppColors.backgroundColor,
      child: SingleChildScrollView(
        child: Container(
          constraints:
              BoxConstraints(minHeight: screenHeight - Dimens.container2xSmall),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.01,
                    vertical: Dimens.spaceLarge),
                child: Column(
                  children: [
                    _HeroSection(bloc: bloc),
                    const Gap(Dimens.button2xLarge),
                    _ActionCardsSection(bloc: bloc),
                    const Gap(Dimens.button2xLarge),
                    _SupportSection(bloc: bloc)
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final HomeBloc bloc;

  const _HeroSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _DesktopImageSlider(bloc: bloc)),
        const Gap(Dimens.space4xLarge),
        Expanded(
          flex: 2,
          child: _GradientCard(
            height: Dimens.containerLarge,
            gradient: [
              AppColors.registerPatientContainerColor,
              AppColors.registerPatientContainerColor.withValues(alpha: 0.8),
            ],
            onTap: () => bloc.add(RegisterPatientTapEvent()),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _CircularIconButton(
                    icon: Images.rightArrow,
                    iconColor: AppColors.primaryBlue2,
                    backgroundColor: AppColors.white),
                const Gap(Dimens.spaceLarge),
                Text(
                    AppLocalization.currentLocalization()
                        .registerYourPatientHere,
                    textAlign: TextAlign.center,
                    style: AppFontTextStyles.textStyleBold().copyWith(
                        fontSize: Dimens.fontSizeTwenty,
                        color: AppColors.homeScreenText,
                        height: 1.4)),
                const Gap(Dimens.radiusXMedium),
                Text(
                  AppLocalization.currentLocalization()
                      .quickAndEasyPatientRegistration,
                  textAlign: TextAlign.center,
                  style: AppFontTextStyles.textStyleMedium().copyWith(
                      fontSize: Dimens.fontSizeFourteen,
                      color: AppColors.homeScreenText.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopImageSlider extends StatelessWidget {
  final HomeBloc bloc;

  const _DesktopImageSlider({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ShadowContainer(
          height: Dimens.containerLarge,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Dimens.radiusXMedium),
            child: LoopPageView.builder(
              controller: bloc.state.scrollController,
              itemCount: bloc.sliderItems.length,
              allowImplicitScrolling: true,
              reverse: false,
              itemBuilder: (context, index) => _SliderItem(
                  sliderItem: bloc.sliderItems[index],
                  onTap: (sliderItem) =>
                      bloc.add(ImageTappedEvent(sliderItem: sliderItem))),
              onPageChanged: (index) =>
                  bloc.add(CurrentIndexEvent(index: index)),
            ),
          ),
        ),
        const Gap(Dimens.radiusXMedium),
        Center(
            child: _DotsIndicator(
                items: bloc.sliderItems,
                currentIndex: bloc.state.currentIndex)),
      ],
    );
  }
}

class _SliderItem extends StatelessWidget {
  final SliderItem sliderItem;
  final Function(SliderItem) onTap;

  const _SliderItem({
    required this.sliderItem,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      onTap: () => onTap(sliderItem),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(Dimens.radiusXMedium),
          child: SvgPicture.asset(sliderItem.imagePath, fit: BoxFit.fitWidth)),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  final List<SliderItem> items;
  final int currentIndex;

  const _DotsIndicator({required this.items, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        items.length,
        (index) => AnimatedContainer(
            duration: TransitionDuration.deBounceTimer,
            margin: const EdgeInsets.symmetric(horizontal: Dimens.space4xSmall),
            width:
                index == currentIndex ? Dimens.spaceLarge : Dimens.space2xSmall,
            height: Dimens.space2xSmall,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimens.space4xSmall),
                color: index == currentIndex
                    ? AppColors.primaryBlue1
                    : AppColors.secondaryGrey3)),
      ),
    );
  }
}

class _ActionCardsSection extends StatelessWidget {
  final HomeBloc bloc;

  const _ActionCardsSection({required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
              title: HomeScreenContainer.captureECG.homeContainerTitleText,
              subtitle:
                  AppLocalization.currentLocalization().captureAndAnalyzeData,
              icon: Images.lightCaptureECGContainer,
              gradient: [
                AppColors.orange,
                AppColors.orange.withValues(alpha: 0.8)
              ],
              onTap: () => bloc.add(HomeContainerTapEvent(
                  homeScreenContainerOption: HomeScreenContainer.captureECG))),
        ),
        const Gap(Dimens.spaceLarge),
        Expanded(
          child: _ActionCard(
              title: HomeScreenContainer.patients.homeContainerTitleText,
              subtitle:
                  AppLocalization.currentLocalization().viewPatientReports,
              icon: Images.lightPatientsContainer,
              gradient: [AppColors.primaryBlue2, AppColors.primaryBlue1],
              onTap: () => bloc.add(HomeContainerTapEvent(
                  homeScreenContainerOption: HomeScreenContainer.patients))),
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
      height: Dimens.containerSmall,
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
          Text(subtitle,
              textAlign: TextAlign.center,
              style: AppFontTextStyles.textStyleMedium()
                  .copyWith(color: AppColors.white)),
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
        color: AppColors.textFieldColor,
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
  final double height;
  final List<Color> gradient;
  final VoidCallback onTap;
  final Widget child;
  final Color? shadowColor;

  const _GradientCard({
    required this.height,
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
        height: height,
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

class _ShadowContainer extends StatelessWidget {
  final double height;
  final Widget child;

  const _ShadowContainer({
    required this.height,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimens.radiusXMedium),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.1),
            blurRadius: Dimens.space3xMedium,
            offset: const Offset(0, Dimens.space2xSmall),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CircularIconButton extends StatelessWidget {
  final String icon;
  final Color iconColor;
  final Color backgroundColor;

  const _CircularIconButton({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Dimens.navigationBarHeight,
      height: Dimens.navigationBarHeight,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: AppColors.black.withValues(alpha: 0.1),
              blurRadius: Dimens.space3xSmall,
              offset: const Offset(0, Dimens.space4xSmall)),
        ],
      ),
      child: Center(
        child: AppSvgIcon(icon, color: iconColor, height: Dimens.space4xLarge),
      ),
    );
  }
}
