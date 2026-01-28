import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_base_architecture_plugin/imports/injector_imports.dart';
import 'package:sizer/sizer.dart';

import 'inject/injector.dart';
import 'main_app.dart';

void main() async {
  debugRepaintRainbowEnabled = false;
  SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent));

  WidgetsFlutterBinding.ensureInitialized();

  await BaseInjector.setup();
  await Injector.setup();

  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.landscapeRight, DeviceOrientation.landscapeLeft,DeviceOrientation.portraitDown,DeviceOrientation.portraitUp]);

  runApp(
      Sizer(builder: (context, orientation, deviceType) => const EntryPoint()));
}
