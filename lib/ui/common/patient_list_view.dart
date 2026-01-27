import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/utils_import.dart';
import '../../service/hive/model/patient_data_hive.dart';
import 'app_inkwell.dart';
import 'container_decoration.dart';
import 'svg_icon.dart';

class PatientListView extends StatelessWidget {
  final List<PatientDataHive> patientData;
  final Function(PatientDataHive) onPatientTap;
  final Function(PatientDataHive) onRemovePatient;
  final bool isRegisteredPatient;

  const PatientListView({
    super.key,
    required this.patientData,
    required this.onPatientTap,
    required this.onRemovePatient,
    required this.isRegisteredPatient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: SingleChildScrollView(
        child: Wrap(
          direction: Axis.horizontal,
          alignment: WrapAlignment.start,
          children: List.generate(
              patientData.length,
              (index) => patientData[index].isVisible
                  ? PatientDetailContainer(
                      offlinePatientData: patientData[index],
                      onPatientTap: onPatientTap,
                      onRemovePatient: onRemovePatient,
                      isRegisteredPatient: isRegisteredPatient,
                    )
                  : const SizedBox()),
        ),
      ),
    );
  }
}

class PatientDetailContainer extends StatelessWidget {
  final PatientDataHive offlinePatientData;
  final Function(PatientDataHive) onPatientTap;
  final Function(PatientDataHive) onRemovePatient;
  final bool isRegisteredPatient;

  const PatientDetailContainer({
    super.key,
    required this.offlinePatientData,
    required this.onPatientTap,
    required this.onRemovePatient,
    required this.isRegisteredPatient,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 30.w,
          margin: EdgeInsets.all(1.h),
          decoration: ContainerDecoration(
              radius: 1.h,
              borderColor: AppColors.registeredPatientContainerColor),
          child: ContainerTopView(
            offlinePatientData: offlinePatientData,
            onPatientTap: onPatientTap,
            onRemovePatient: onRemovePatient,
            isRegisteredPatient: isRegisteredPatient,
          ),
        ),
      ],
    );
  }
}

class ContainerTopView extends StatelessWidget {
  final PatientDataHive offlinePatientData;
  final Function(PatientDataHive) onPatientTap;
  final Function(PatientDataHive) onRemovePatient;
  final bool isRegisteredPatient;

  const ContainerTopView({
    super.key,
    required this.offlinePatientData,
    required this.onPatientTap,
    required this.onRemovePatient,
    required this.isRegisteredPatient,
  });

  @override
  Widget build(BuildContext context) {
    return AppInkWell(
      onTap: () => onPatientTap(offlinePatientData),
      child: Padding(
        padding: EdgeInsets.all(1.5.h),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Row(
                  children: [
                    AppSvgIcon(
                      Images.groupIcon,
                      width: 6.h,
                      height: 6.h,
                    ),
                    SizedBox(width: 1.5.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${offlinePatientData.fName ?? ''}${(offlinePatientData.mName != null && offlinePatientData.mName!.isNotEmpty) ? ' ${offlinePatientData.mName}' : ''} ${offlinePatientData.lName ?? ''}',
                            style: AppFontTextStyles.textStyleBold().copyWith(
                                fontSize: 12.sp,
                                overflow: TextOverflow.visible),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            offlinePatientData.mobileNumber ?? '',
                            style: AppFontTextStyles.textStyleMedium().copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.registeredPatientTextColor,
                                overflow: TextOverflow.visible),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 0.5.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${offlinePatientData.genderName} | ${offlinePatientData.age}',
                                  style: AppFontTextStyles.textStyleMedium()
                                      .copyWith(
                                          fontSize: 10.sp,
                                          color: AppColors
                                              .registeredPatientTextColor,
                                          overflow: TextOverflow.visible),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                AppDateUtils.dateToString(
                                    offlinePatientData.dateTime ??
                                        DateTime.now()),
                                style: AppFontTextStyles.textStyleMedium()
                                    .copyWith(
                                        fontSize: 10.sp,
                                        color: AppColors
                                            .registeredPatientTextColor,
                                        overflow: TextOverflow.visible),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              isRegisteredPatient
                  ? VerticalDivider(
                      color: AppColors.dividerColor,
                      thickness: 0.2.w,
                    )
                  : const SizedBox(),
              isRegisteredPatient
                  ? IconButton(
                      icon: Icon(
                        Icons.cancel_outlined,
                        color: AppColors.primaryBlue1,
                        size: 3.h,
                      ),
                      onPressed: () => onRemovePatient(offlinePatientData),
                    )
                  : Padding(
                      padding: EdgeInsets.only(left: 1.w),
                      child: Text(
                        AppDateUtils().formatDateString(
                            offlinePatientData.dateTime.toString()),
                        style: TextStyle(fontSize: 9.sp),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
