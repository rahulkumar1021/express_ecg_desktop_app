import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/utils/utils_import.dart';

class AppToast extends StatelessWidget {
  final String message;
  final Color? textColor;
  final Color? backgroundColor;

  const AppToast({
    required this.message,
    super.key,
    this.textColor = AppColors.white,
    this.backgroundColor = AppColors.primaryBlue1,
  });

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
        child: Align(
            alignment: Alignment.center,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                  child: Container(
                      decoration: ShapeDecoration(
                          shape: const StadiumBorder(), color: backgroundColor),
                      padding: const EdgeInsets.symmetric(
                          horizontal: Dimens.paddingLarge,
                          vertical: Dimens.padding2xSmall),
                      child: Text(message,
                          style: AppFontTextStyles.textStyleBold()
                              .copyWith(color: textColor),
                          overflow: TextOverflow.visible)))
            ])));
  }
}
