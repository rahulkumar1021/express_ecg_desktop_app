import 'package:flutter/material.dart';

import '../../core/utils/colors.dart';
import '../../core/utils/dimens.dart';
import '../../core/utils/styles.dart';
import '../common/container_decoration.dart';

class DateSelectionView extends StatelessWidget {
  final String startDateString;
  final String endDateString;
  final Function()? onRefreshButtonTap;
  final Function()? onStartCalenderViewTap;
  final Function()? onEndCalenderViewTap;

  const DateSelectionView(
      {super.key,
      required this.startDateString,
      required this.endDateString,
      this.onRefreshButtonTap,
      this.onStartCalenderViewTap,
      this.onEndCalenderViewTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimens.space4xSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 1,
            child: Container(
              decoration: ContainerDecoration(
                  radius: Dimens.radius2xSmall,
                  backgroundColor: AppColors.primaryBlue2),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: _DateViewContainer(
                      onCalenderViewTap: onStartCalenderViewTap,
                      dateText: startDateString,
                    ),
                  ),
                  Text(
                    '-',
                    style: AppFontTextStyles.appbarTextStyle()
                        .copyWith(color: AppColors.white),
                  ),
                  Expanded(
                    flex: 1,
                    child: _DateViewContainer(
                      onCalenderViewTap: onEndCalenderViewTap,
                      dateText: endDateString,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _IconContainer(
            iconData: Icons.refresh,
            onTap: onRefreshButtonTap,
          ),
        ],
      ),
    );
  }
}

class _IconContainer extends StatelessWidget {
  final IconData iconData;
  final Function()? onTap;

  const _IconContainer({required this.iconData, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ContainerDecoration(
          radius: Dimens.radiusXMedium,
          backgroundColor: AppColors.primaryBlue1),
      margin: const EdgeInsets.only(left: Dimens.fontSizeFourteen),
      padding: const EdgeInsets.all( Dimens.space5xSmall),
      child: IconButton(
        icon: Icon(iconData, color: AppColors.white),
        onPressed: onTap,
      ),
    );
  }
}

class _DateViewContainer extends StatelessWidget {
  final String dateText;
  final Function()? onCalenderViewTap;

  const _DateViewContainer({
    required this.onCalenderViewTap,
    required this.dateText,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onCalenderViewTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(Dimens.spaceSmall),
        child: Text(dateText,
            style: AppFontTextStyles.appbarTextStyle().copyWith(
                fontSize: Dimens.fontSizeFourteen,
                color: AppColors.white,
                fontWeight: FontWeight.w500)),
      ),
    );
  }
}
