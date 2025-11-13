import 'package:flutter/material.dart';

import '../../core/utils/colors.dart';

DateTime globalFirstDate = DateTime(1950);

Future<DateTime?> pickDateDialog(
    {required BuildContext context,
    required DateTime initialDate,
    DateTime? firstDate,
    DateTime? lastDate}) {
  return showDatePicker(
          context: context,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppColors.primaryBlue2,
                  onPrimary: AppColors.white,
                  onSurface: AppColors.black,
                ),
              ),
              child: child!,
            );
          },
          initialDate: initialDate,
          initialEntryMode: DatePickerEntryMode.calendarOnly,
          firstDate: firstDate ?? globalFirstDate,
          lastDate: lastDate ?? DateTime.now())
      .then((pickedDate) {
    if (pickedDate == null) {
      return null;
    } else {
      return pickedDate;
    }
  });
}
