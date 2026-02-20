import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../../service/hive/model/patient_data_hive.dart';

Future<File> generatePDF({required PatientDataHive patientData,required String userName}) async {
  final pdf = pw.Document();

  final backgroundImageFirstPage = pw.MemoryImage(
    (await rootBundle.load(Images.pdfBackgroundFirstPage)).buffer.asUint8List(),
  );

  String address = patientData.address ?? '';
  String deviceID = patientData.deviceId ?? '';

  pdf.addPage(
    pw.Page(
      build: (context) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Container(
            height: double.infinity,
            width: double.infinity,
            alignment: pw.Alignment.center,
            margin: const pw.EdgeInsets.fromLTRB(DimensPdf.fifty,
                DimensPdf.eighty, DimensPdf.fifty, DimensPdf.forty),
            child: pw.Column(
              children: [
                pw.SizedBox(height: DimensPdf.five),
                pw.Container(
                    child: pw.Row(children: [
                  pw.SizedBox(width: DimensPdf.fortyFour),
                  pw.Container(
                    width: DimensPdf.twoTen,
                    child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            '${patientData.fName} ${patientData.mName != null ? '${patientData.mName} ' : ''}${patientData.lName}',
                            style: const pw.TextStyle(
                              fontSize: Dimens.fontSizeTen,
                            ),
                          ),
                          pw.SizedBox(height: DimensPdf.three),
                          pw.Text(
                              '${patientData.genderName} | ${patientData.age}',
                              style: const pw.TextStyle(
                                  fontSize: Dimens.fontSizeEight)),
                        ]),
                  ),
                  pw.SizedBox(width: DimensPdf.thirty),
                  pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('''
${AppLocalization.currentLocalization().reportedOn} ${DateFormat(DateConstants.submitVitals).format(patientData.dateTime!)}''',
                            style: const pw.TextStyle(
                                fontSize: Dimens.fontSizeEight,
                                color: textColor)),
                        pw.SizedBox(height: DimensPdf.six),
                        address.isEmpty?pw.SizedBox(height: DimensPdf.six):pw.SizedBox(),
                        pw.SizedBox(
                          child: pw.Text(
                              address.length > DimensPdf.fifty
                                  ? address.replaceRange(
                                      AppConstants.addressLength,
                                      address.length,
                                      '...')
                                  : address,
                              style: const pw.TextStyle(
                                  fontSize: Dimens.fontSizeEight,
                                  color: textColor),
                              maxLines: 1),
                        )
                      ]),
                ])),
                pw.SizedBox(height: DimensPdf.twentyTwo),
                deviceID.isNotEmpty?
                pw.Row( children: [
                  pw.Container(
                      padding: const pw.EdgeInsets.only(left: DimensPdf.hundred),
                      child: pw.Text(deviceID,
                          style: valueTextStyle)),
                  pw.Container(
                      padding: const pw.EdgeInsets.only(left: DimensPdf.twoHundred),
                      child:
                      pw.Text(patientData.hr ?? '-', style: valueTextStyle)),
                ]): pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.only(left: DimensPdf.four00),
                    child: pw.Text(patientData.hr ?? '-',
                        style: valueTextStyle)),
                pw.SizedBox(height: DimensPdf.fifteen),
                patientData.ecgImage != null && patientData.ecgImage!.isNotEmpty
                    ? pw.Container(
                        height: DimensPdf.ecgImageHeight,
                        width: double.infinity,
                        alignment: pw.Alignment.center,
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: DimensPdf.eight),
                        child: pw.Image(
                            pw.MemoryImage(
                                (patientData.ecgImage!).buffer.asUint8List()),
                            fit: pw.BoxFit.fill),
                      )
                    : pw.Container(
                        height: DimensPdf.ecgImageHeight,
                        width: double.infinity,
                        alignment: pw.Alignment.center,
                        padding: const pw.EdgeInsets.symmetric(
                            horizontal: DimensPdf.eight),
                      ),
                pw.SizedBox(height: DimensPdf.sixty),
                _commonRow(
                    value1: patientData.pr ?? '-',
                    value2: patientData.qt ?? '-',
                    value3: patientData.pxis ?? '-'),
                pw.SizedBox(height: DimensPdf.twenty),
                _commonRow(
                    value1: patientData.st ?? '-',
                    value2: patientData.qtc ?? '-',
                    value3: patientData.qxis ?? '-'),
                pw.SizedBox(height: DimensPdf.twenty),
                _commonRow(
                    value1: patientData.rr ?? '-',
                    value2: patientData.qrs ?? '-',
                    value3: patientData.txis ?? '-'),
                pw.SizedBox(height: DimensPdf.fiftyFour),
                _commonRow(
                    value1: patientData.systolic ?? '0',
                    value2: patientData.diastolic ?? '0',
                    value3: patientData.spo2 ?? '0'),
                pw.SizedBox(height: DimensPdf.sixtyFive),
                pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.only(left: DimensPdf.three55),
                    child: pw.Text(
                              '$userName | ${DateFormat(DateConstants.submitVitals).format(DateTime.now()).toString()}',
                        style:
                        const pw.TextStyle(fontSize: DimensPdf.seven)))
              ],
            ),
          )),
      pageTheme: pw.PageTheme(
        theme: pw.ThemeData.withFont(),
        buildBackground: (context) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Container(
            margin: const pw.EdgeInsets.all(DimensPdf.five),
            width: double.infinity,
            height: double.infinity,
            child: pw.Stack(
              alignment: pw.Alignment.center,
              children: [
                pw.Container(
                  child: pw.Image(backgroundImageFirstPage),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Directory appDocDirectory = await getApplicationDocumentsDirectory();
  final file = File('${appDocDirectory.path}/${patientData.fName}.pdf');
  await file.writeAsBytes(await pdf.save());
  return file;
}

pw.Widget _commonRow({
  required String value1,
  required String value2,
  required String value3,
}) =>
    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
      pw.Container(
          width: DimensPdf.fifty,
          child: pw.Text(value1,
              style: valueTextStyle, textAlign: pw.TextAlign.end)),
      pw.SizedBox(width: DimensPdf.oneTen),
      pw.Container(
          width: DimensPdf.fifty,
          child: pw.Text(value2,
              style: valueTextStyle, textAlign: pw.TextAlign.end)),
      pw.SizedBox(width: DimensPdf.oneSixteen),
      pw.Container(
          width: DimensPdf.fifty,
          child: pw.Text(value3,
              style: valueTextStyle, textAlign: pw.TextAlign.end)),
      pw.SizedBox(width: DimensPdf.ten),
    ]);

final valueTextStyle = pw.TextStyle(
    fontSize: Dimens.fontSizeEight, fontWeight: pw.FontWeight.bold);

final valueRateTextStyle = pw.TextStyle(
  fontSize: Dimens.fontSizeEight,
  fontWeight: pw.FontWeight.normal,
);

const textColor = PdfColor.fromInt(0x202124);
