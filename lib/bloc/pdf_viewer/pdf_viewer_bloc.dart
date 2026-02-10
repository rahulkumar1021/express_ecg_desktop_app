import 'dart:io';

import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';

import '../../localization/app_localization.dart';
import '../../service/download_report/download_report.dart';
import 'pdf_viewer_contract.dart';

class PDFViewerBloc extends BaseBloc<PDFViewerEvent, PDFViewerData> {
  PDFViewerBloc(this._downloadFileService) : super(initState) {
    on<InitPDFViewerEvent>(_initPDFViewerEvent);
    on<DownloadButtonTapEvent>(_downloadButtonTapEvent);
    on<PrintButtonTapEvent>(_printButtonTapEvent);
    on<OpenReportEvent>(_openReportEvent);
    on<ShareButtonTapEvent>(_shareButtonTapEvent);
    on<UpdatePDFViewerState>((event, emit) => emit(event.state));
  }

  final DownloadFileService _downloadFileService;

  static PDFViewerData get initState => (PDFViewerDataBuilder()
    ..state = ScreenState.loading
    ..fileName = ''
    ..errorMessage = '')
      .build();

  void _initPDFViewerEvent(InitPDFViewerEvent event, __) {
    add(UpdatePDFViewerState(state.rebuild((u) => u
      ..fileName = event.fileName
      ..file = event.file)));
    add(OpenReportEvent());
  }

  void _shareButtonTapEvent(_, __) =>
      Share.shareXFiles([XFile(state.file!.path)]);

  void _downloadButtonTapEvent(_, __) async {
    final file = await _downloadFileService.downloadFileToDownloads(
      sourceFile: state.file!,
      fileName: '${state.fileName}.pdf',
    );
    (file == null)
        ? add(UpdatePDFViewerState(state.rebuild((u) => u
      ..state = ScreenState.error
      ..errorMessage =
          AppLocalization.currentLocalization().noPatientDataFound)))
        : add(UpdatePDFViewerState(state.rebuild((u) => u
      ..file = file
      ..state = ScreenState.content)));
    dispatchViewEvent(DisplayMessage(
        message: AppLocalization.currentLocalization()
            .reportDownloadedInDownloadsFolder,
        type: DisplayMessageType.toast));
  }

  void _printButtonTapEvent(_, __) async {
    try {
      if (state.file == null) {
        dispatchViewEvent(DisplayMessage(
            message: 'No file available to print',
            type: DisplayMessageType.toast));
        return;
      }
      final printers = await Printing.listPrinters();
      if (printers.isEmpty) {
        dispatchViewEvent(DisplayMessage(
            message: 'AppLocalization.currentLocalization().noPrinterConnected',
            type: DisplayMessageType.toast));
        return;
      }
      final pdfBytes = await state.file!.readAsBytes();
      final result = await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: state.fileName,
      );
      if (result) {
        dispatchViewEvent(DisplayMessage(
            message: 'Document sent to printer successfully',
            type: DisplayMessageType.toast));
      } else {
        dispatchViewEvent(DisplayMessage(
            message: 'Print operation was cancelled',
            type: DisplayMessageType.toast));
      }
    } catch (e) {
      dispatchViewEvent(DisplayMessage(
          message: 'Failed to print: ${e.toString()}',
          type: DisplayMessageType.toast));
    }
  }

  void _openReportEvent(_, __) async {
    File? file = await _downloadFileService.downloadFile(
        sourceFile: state.file!, fileName: '${state.fileName}.pdf');
    (file == null)
        ? add(UpdatePDFViewerState(state.rebuild((u) => u
      ..state = ScreenState.error
      ..errorMessage =
          AppLocalization.currentLocalization().noPatientDataFound)))
        : add(UpdatePDFViewerState(state.rebuild((u) => u
      ..file = file
      ..state = ScreenState.content)));
  }
}