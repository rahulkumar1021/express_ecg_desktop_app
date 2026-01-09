import 'package:flutter/material.dart';
import '../../core/utils/utils_import.dart';
import 'app_image_filters.dart';

class AppToast extends StatelessWidget {
  final String message;

  const AppToast({
    required this.message,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Dimens.space2xLarge),
      child: BackdropFilter(
        filter: AppImageFilters.blur_low,
        child: Container(
          decoration:  const ShapeDecoration(
            shape: StadiumBorder(),
            color: AppColors.primaryBlue1,
          ),
          padding:  const EdgeInsets.symmetric(
              horizontal: Dimens.space2xLarge, vertical: Dimens.spaceLarge),
          child: Text(message,
              style: AppFontTextStyles.textStyleBold()
                  .copyWith(color: AppColors.white),
              overflow: TextOverflow.visible),
        ),
      ),
    );
  }
}
