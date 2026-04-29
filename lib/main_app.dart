import 'dart:io';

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

  // Tracks how many times we went inactive WITHOUT a matching resume.
  // The Windows print dialog fires: inactive -> (detached on some builds) -> resumed
  // A real window close fires: inactive -> detached (no resume follows)
  // We use a short timer so that if resumed fires quickly after detached,
  // we know it was a native dialog (print/file picker) — not a real close.
  bool _isPrintOrNativeDialogOpen = false;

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
      currentRouteName = previousRoute?.settings.name ?? ''  ;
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
    // On Windows, native dialogs (print dialog, file picker, etc.) cause
    // the Flutter window to temporarily lose focus. This fires lifecycle
    // events in this order:
    //   inactive → (sometimes detached) → resumed
    //
    // A real app close fires:
    //   inactive → detached   (no resumed ever follows)
    //
    // The old code did:  detached → DisposeEvent → exit(0)
    // This killed the app the moment the print dialog opened.
    //
    // Fix: On Windows we NEVER call DisposeEvent from lifecycle events.
    // The Windows runner's SetQuitOnClose(true) already handles real close.
    // On other platforms (Android/iOS) keep original behavior.

    if (Platform.isWindows) {
      // On Windows only respond to inactive and resumed — ignore detached.
      // The OS will terminate the process on real window close via
      // SetQuitOnClose(true) in the Windows runner (main.cpp).
      if (state == AppLifecycleState.inactive) {
        bloc.add(InActiveEvent());
      } else if (state == AppLifecycleState.resumed) {
        bloc.add(AppResumedEvent());
      }
      // Do NOT handle detached on Windows — it fires for print dialogs,
      // file pickers, and any other native Win32 child window, not just
      // real app termination.
      return;
    }

    // Non-Windows platforms: keep original behavior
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