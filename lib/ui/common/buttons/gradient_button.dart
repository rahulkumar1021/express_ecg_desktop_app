import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/utils/colors.dart';
import '../../../core/utils/dimens.dart';
import '../../../core/utils/styles.dart';

class GradientButton extends StatelessWidget {
  final String title;
  final String? image;
  final TextStyle? titleTextStyle;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color? disabledColor;
  final bool backgroundColor;
  final bool hasBorder;
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final bool isEnabled;
  final double height;
  final double width;
  final double imageWidth;
  final double imageHeight;

  const GradientButton({
    this.title = '',
    this.image,
    this.titleTextStyle,
    this.onTap,
    this.isLoading = false,
    this.disabledColor = AppColors.secondaryGrey2,
    this.backgroundColor = true,
    this.hasBorder = false,
    this.borderColor = AppColors.secondaryGrey2,
    this.borderWidth = Dimens.borderWidthSmall,
    this.borderRadius = Dimens.radiusSmall,
    this.isEnabled = true,
    this.height = Dimens.buttonLarge,
    this.width = double.infinity,
    this.imageHeight = Dimens.icon2xSmall,
    this.imageWidth = Dimens.icon2xSmall,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 375.0),
      height: height,
      width: width,
      child: ElevatedButton(
        onPressed: isLoading || !isEnabled ? null : onTap,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            side: BorderSide(
                color: borderColor, width: borderWidth, style: hasBorder ? BorderStyle.solid : BorderStyle.none),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          textStyle: titleTextStyle ?? AppFontTextStyles.buttonTextStyle(),
        ),
        child: Ink(
          decoration: BoxDecoration(
              color: backgroundColor ? AppColors.primaryBlue1 : AppColors.primaryBlue2,
              borderRadius: BorderRadius.circular(Dimens.radiusSmall)),
          child: Container(
            alignment: Alignment.center,
            child: isLoading
                ? SizedBox(
                    width: Dimens.iconSmall,
                    height: Dimens.iconSmall,
                    child: CircularProgressIndicator(
                      strokeWidth: Dimens.borderWidthLarge,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                    ),
                  )
                : _TextWithIcon(
                    title: title,
                    style: titleTextStyle ?? AppFontTextStyles.buttonTextStyle(),
                    imageWidth: imageWidth,
                    imageHeight: imageHeight,
                    image: image,
                  ),
          ),
        ),
      ),
    );
  }
}

class _TextWithIcon extends StatelessWidget {
  final String title;
  final TextStyle style;

  final String? image;
  final double imageWidth;
  final double imageHeight;

  const _TextWithIcon(
      {required this.title, required this.style, required this.imageWidth, required this.imageHeight, this.image});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: style,
        ),
        image != null ? const Spacer() : const SizedBox(),
        image != null
            ? Padding(
                padding: const EdgeInsets.only(right: Dimens.space2xSmall),
                child: SvgPicture.asset(
                  image!,
                  width: imageWidth,
                  height: imageHeight,
                  colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                ),
              )
            : const SizedBox(),
      ],
    );
  }
}
