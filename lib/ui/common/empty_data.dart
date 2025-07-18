import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import 'svg_icon.dart';

class EmptyDataContent extends StatelessWidget {
  const EmptyDataContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.only(top: Dimens.spaceSmall),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const AppSvgIcon(Images.emptyList),
              const Gap(Dimens.spaceSmall),
              Text(
                AppLocalization.currentLocalization().noPatientDataFound,
                style: AppFontTextStyles.textStyleMedium()
                    .copyWith(color: AppColors.titleText),
              )
            ],
          ),
        ));
  }
}
