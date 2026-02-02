import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/extension/navigation_extensions.dart';
import 'package:flutter_svg/svg.dart';
import 'package:photo_view/photo_view.dart';
import '../../core/utils/utils_import.dart';
import 'dart:typed_data';

class ImagePreviewDialog extends StatelessWidget {
  final Uint8List image;
  final PhotoViewScaleStateController photoViewScaleStateController =
      PhotoViewScaleStateController();

  ImagePreviewDialog({required this.image, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimens.fontSizeTwenty),
      child: Stack(alignment: Alignment.center, children: [
        BackdropFilter(
            filter: ImageFilter.blur(
                sigmaX: Dimens.fontSizeEight, sigmaY: Dimens.fontSizeEight),
            child: PhotoView.customChild(
                backgroundDecoration:
                    const BoxDecoration(color: AppColors.transparent),
                basePosition: Alignment.center,
                scaleStateCycle: defaultScaleStateCycle,
                minScale: PhotoViewComputedScale.contained * 0.95,
                tightMode: true,
                maxScale: PhotoViewComputedScale.covered * 4.0,
                initialScale: PhotoViewComputedScale.contained * 0.8,
                enableRotation: false,
                child: Image.memory(
                  image,
                ))),
        Positioned(
            top: Dimens.spaceXLarge,
            right: Dimens.spaceMedium,
            child: GestureDetector(
                child: SvgPicture.asset(Images.cancel,
                    colorFilter: const ColorFilter.mode(
                        AppColors.white, BlendMode.srcIn),
                    width: Dimens.iconSmall,
                    height: Dimens.iconSmall),
                onTap: () => context.pop()))
      ]),
    );
  }
}
