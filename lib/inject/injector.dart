// ignore_for_file: constant_identifier_names

import 'package:flutter_base_architecture_plugin/core/event_bus.dart';
import 'package:flutter_base_architecture_plugin/imports/api_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/localization_imports.dart';
import 'package:flutter_base_architecture_plugin/inject/base_injector.dart';

import '../api/api_names.dart';
import '../bloc/admin/admin_auth_bloc.dart';
import '../bloc/admin/admin_bloc.dart';
import '../bloc/admin/create_admin_bloc.dart';
import '../bloc/ecg_capture/ecg_capture_bloc.dart';
import '../bloc/full_screen_error/full_screen_error_bloc.dart';
import '../bloc/home/home_bloc.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/main_app/main_app_bloc.dart';
import '../bloc/patient_registration/patient_registration_bloc.dart';
import '../bloc/pdf_viewer/pdf_viewer_bloc.dart';
import '../bloc/registered_patient/registered_patient_bloc.dart';
import '../bloc/reported_patient/reported_patient_bloc.dart';
import '../bloc/save_ecg/save_ecg_bloc.dart';
import '../bloc/signup/signup_bloc.dart';
import '../core/cache/preference_store.dart';
import '../localization/en.dart';
import '../service/download_report/download_report.dart';
import '../service/ecg_device/ecg_android_device_service.dart';
import '../service/ecg_device/ecg_device_service.dart';
import '../service/ecg_image/ecg_image_service.dart';
import '../service/hive/hive_service.dart';
import '../service/main_app/user_service.dart';
import '../service/multipara/express_ecg_service.dart';

part 'injector.g.dart';

abstract class Injector extends BaseInjector {
  static late KiwiContainer container;

  static Future<bool> setup() async {
    container = BaseInjector.baseContainer;

    _$Injector()._configure();

    await container.resolve<PreferenceStore>().init();
    await container.resolve<HiveService>().init();

    container
        .resolve<LocalizationService>()
        .addLocalizations(localizationList: [
      AppEnglishLocalization(),
    ]);

    container
        .resolve<RestApiClient>()
        .setConfiguration(container.resolve<RestApiClient>().getConfiguration);

    return true;
  }

  void _configure() {
    // Configure modules here
    _registerConstants();
    _registerServices();
    _registerCache();
    _registerMiscModules();
    _registerBlocProviders();
  }

  void _registerConstants() {
    container.registerSingleton((c) => API_URL_IN, name: API_KEY);
  }

  /// Register Data Stores
  @Register.singleton(PreferenceStore)
  void _registerCache();

  /// Register Misc
  void _registerMiscModules();

  void _registerServices();

  @Register.singleton(UserService)
  @Register.singleton(ExpressECGService)
  @Register.singleton(HiveService)
  @Register.singleton(EcgDeviceService)
  @Register.singleton(EcgAndroidDeviceService)
  @Register.singleton(GraphHelperService)
  @Register.singleton(DownloadFileService)

  /// Register Bloc dependencies
  @Register.factory(LoginBloc)
  @Register.factory(SignUpBloc)
  @Register.factory(MainAppBloc)
  @Register.factory(AdminBloc)
  @Register.factory(AdminAuthBloc)
  @Register.factory(CreateAdminBloc)
  @Register.factory(FullScreenErrorBloc)
  @Register.factory(HomeBloc)
  @Register.factory(ECGCaptureBloc)
  @Register.factory(PatientRegistrationBloc)
  @Register.factory(RegisteredPatientBloc)
  @Register.factory(SaveEcgBloc)
  @Register.factory(ReportedPatientBloc)
  @Register.factory(PDFViewerBloc)
  void _registerBlocProviders();
}
