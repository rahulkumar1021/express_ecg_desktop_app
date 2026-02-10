import 'dart:io';

import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';

part 'pdf_viewer_contract.g.dart';

abstract class PDFViewerData
    implements Built<PDFViewerData, PDFViewerDataBuilder> {
  factory PDFViewerData([void Function(PDFViewerDataBuilder) updates]) =
      _$PDFViewerData;

  PDFViewerData._();

  ScreenState get state;

  String get fileName;

  File? get file;

  String? get errorMessage;
}

abstract class PDFViewerEvent {}

class InitPDFViewerEvent extends PDFViewerEvent {
  final File file;
  final String fileName;

  InitPDFViewerEvent({required this.file, required this.fileName});
}

class DownloadButtonTapEvent extends PDFViewerEvent {}

class PrintButtonTapEvent extends PDFViewerEvent {}

class ShareButtonTapEvent extends PDFViewerEvent {}

class OpenReportEvent extends PDFViewerEvent {}

class UpdatePDFViewerState extends PDFViewerEvent {
  final PDFViewerData state;

  UpdatePDFViewerState(this.state);
}
