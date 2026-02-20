import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/utils_imports.dart';

import 'bloc/main_app/main_app_bloc.dart';
import 'bloc/main_app/main_app_contract.dart';
import 'core/constants.dart';
import 'core/utils/utils_import.dart';
import 'ui/admin/admin_screen.dart';
import 'ui/admin/create_admin_screen.dart';
import 'ui/common/app_loader.dart';
import 'ui/full_screen_error/full_screen_error.dart';
import 'ui/home/home_screen.dart';
import 'ui/login/login_screen.dart';

class EntryPoint extends StatefulWidget {
  const EntryPoint({super.key});

  @override
  State<EntryPoint> createState() => _EntryPointState();
}

class _EntryPointState extends BaseState<MainAppBloc, EntryPoint>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();

    navigatorKey = GlobalKey<NavigatorState>();
    middleware = NavigatorMiddleware<PageRoute>(onPush: (route, previousRoute) {
      currentRouteName = route.settings.name ?? '';
      debugPrint('#### Route Name : ${route.settings.name ?? ''}');
    }, onReplace: (route, previousRoute) {
      currentRouteName = route.settings.name ?? '';
      debugPrint('#### Route Name : ${route.settings.name ?? ''}');
    }, onPop: (route, previousRoute) {
      currentRouteName = previousRoute?.settings.name ?? '';
      debugPrint('#### Route Name : ${route.settings.name ?? ''}');
    }, onRemove: (route, previousRoute) {
      currentRouteName = previousRoute?.settings.name ?? '';
      debugPrint('#### Route Name : ${route.settings.name ?? ''}');
    });
    WidgetsBinding.instance.addObserver(this);
    bloc.add(InitEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MainAppBloc>(
        create: (_) => bloc,
        child: BlocBuilder<MainAppBloc, MainAppData>(
            builder: (_, __) => MaterialApp(
                navigatorKey: navigatorKey,
                theme: ThemeData(
                    appBarTheme: AppBarTheme(color: AppColors.backgroundColor)),
                home: _MainContent(bloc: bloc),
                debugShowCheckedModeBanner: false,
                supportedLocales:
                    AppConstants.localizationList.toLocaleList())));
  }

  @override
  void onViewEvent(ViewAction event) {
    switch (event.runtimeType) {
      case const (ChangeTheme):
        _forceRebuildWidgets();
      case const (NavigateScreen):
        buildHandleActionEvent(event as NavigateScreen);
    }
  }

  Future<void> buildHandleActionEvent(NavigateScreen screen) async {
    switch (screen.target) {
      case AppRoutes.loginScreen:
        navigatorKey.currentContext?.pushAndRemoveUntil(
            settings: RouteSettings(
              name: screen.target,
            ),
            builder: (context) => const LoginScreen());
    }
  }

  void _forceRebuildWidgets() {
    void rebuild(Element widget) {
      widget.markNeedsBuild();
      widget.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      bloc.add(DisposeEvent());
    } else if (state == AppLifecycleState.inactive) {
      bloc.add(InActiveEvent());
    } else if (state == AppLifecycleState.resumed) {
      bloc.add(AppResumedEvent());
    }
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final MainAppBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const AppLoader();

      case ScreenState.content:
        if (bloc.state.isAdminCreated == false) {
          return const CreateAdminScreen();
        }
        if (bloc.state.isLoggedIn != true) {
          return const LoginScreen();
        }
        if (bloc.state.isAdmin == true) {
          return const AdminScreen();
        }
        return const HomeScreen();

      default:
        return FullScreenError(onRetryTap: () => bloc.add(InitEvent()));
    }
  }
}
