import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/utils/colors.dart';
import '../../core/utils/dimens.dart';
import '../../core/utils/styles.dart';
import '../../localization/app_localization.dart';
import 'app_text_field.dart';
import 'container_decoration.dart';

class SearchPatientView extends StatelessWidget {
  final Function(String) textChanged;

  const SearchPatientView({
    super.key,
    required this.textChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ContainerDecoration(radius: Dimens.radiusXMedium),
      width: Platform.isWindows ? Dimens.containerXMedium : 150,
      height: Dimens.buttonXLarge,
      child: AppTextField(
        borderColor: AppColors.primaryBlue1,
        borderRadius: Dimens.radiusXMedium,
        hintTextStyle: AppFontTextStyles.textStyleSmall()
            .copyWith(color: AppColors.hintTextColor),
        hintText: AppLocalization.currentLocalization().searchPatient,
        prefix: const Icon(
          Icons.search,
          color: AppColors.primaryBlue1,
        ),
        textChanged: (text) => textChanged(text),
      ),
    );
  }
}
