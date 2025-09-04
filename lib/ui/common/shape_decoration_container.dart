import 'package:flutter/material.dart';
import '../../core/utils/dimens.dart';

class ShapeDecorationContainer extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double elevation;
  final double radius;
  final Gradient? gradient;
  final double? height;

  final double? width;
  final EdgeInsetsGeometry? padding;

  const ShapeDecorationContainer({
    super.key,
    required this.child,
    this.color,
    this.gradient,
    this.padding,
    this.radius = Dimens.space2xSmall,
    this.elevation = Dimens.space4xSmall,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      elevation: 0,
      color: color,
      child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.all(
              Radius.circular(radius),
            ),
          ),
          child: child),
    );
  }
}
