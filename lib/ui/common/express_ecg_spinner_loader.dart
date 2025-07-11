import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../../core/utils/utils_import.dart';

class ExpressEcgSpinnerLoader extends StatelessWidget {
  final double? size;

  const ExpressEcgSpinnerLoader({this.size, super.key});

  @override
  Widget build(BuildContext context) {
    return SpinKitSpinningLines(
        color: AppColors.artemLogo, size: size ?? Dimens.containerHeight);
  }
}
