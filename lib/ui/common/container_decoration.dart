import 'package:flutter/material.dart';

import '../../core/utils/colors.dart';
import '../../core/utils/dimens.dart';

class ContainerDecoration extends BoxDecoration {
  final double radius;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;

  ContainerDecoration(
      {required this.radius,
      this.backgroundColor = AppColors.white,
      this.borderColor = AppColors.white,
      this.borderWidth = 0.0})
      : super(
          borderRadius: BorderRadius.circular(radius),
          color: backgroundColor,
          border: Border.all(width: borderWidth, color: borderColor),
          boxShadow: [
            const BoxShadow(
                color: AppColors.boxShadowColor,
                blurRadius: Dimens.spaceMin,
                blurStyle: BlurStyle.outer,
                spreadRadius: 0,
                offset: Offset(0, 0)),
          ],
        );
}
