import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:gap/gap.dart';

import '../../bloc/pdf_viewer/pdf_viewer_bloc.dart';
import '../../bloc/pdf_viewer/pdf_viewer_contract.dart';
import '../../core/utils/transition_duration.dart';
import '../../core/utils/utils_import.dart';
import '../../localization/app_localization.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../common/common_app_bar.dart';
import '../full_screen_error/full_screen_error.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PDFViewerScreen extends StatefulWidget {
  final File file;
  final String fileName;

  const PDFViewerScreen(
      {super.key, required this.file, required this.fileName});

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends BaseState<PDFViewerBloc, PDFViewerScreen> {
  @override
  void initState() {
    super.initState();
    bloc.add(InitPDFViewerEvent(fileName: widget.fileName, file: widget.file));
  }

  @override
  void onViewEvent(ViewAction event) {
    switch (event.runtimeType) {
      case const (DisplayMessage):
        _buildHandleMessage(event as DisplayMessage);
    }
  }

  void _buildHandleMessage(DisplayMessage displayMessage) {
    final message = displayMessage.message;
    final type = displayMessage.type;
    switch (type) {
      case DisplayMessageType.toast:
        context.showToast(AppToast(message: message ?? ''),
            duration: TransitionDuration.superSlow);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PDFViewerBloc>(
        create: (BuildContext context) => bloc,
        child: BlocBuilder<PDFViewerBloc, PDFViewerData>(
            builder: (_, __) => Scaffold(
                backgroundColor: AppColors.backgroundColor,
                appBar: CommonAppBar(
                  title: bloc.state.fileName,
                  hideLeading: false,
                  actions: [
                    Row(
                      children: [
                        Visibility(
                          visible: bloc.state.file != null,
                          child: ElevatedButton(
                            onPressed: () => bloc.add(PrintButtonTapEvent()),
                            child: Row(
                              children: [
                                Text(AppLocalization.currentLocalization()
                                    .print),
                                const Gap(Dimens.space2xSmall),
                                const Icon(Icons.print)
                              ],
                            ),
                          ),
                        ),
                        const Gap(Dimens.spaceXSmall),
                        Visibility(
                          visible: bloc.state.file != null,
                          child: ElevatedButton(
                            onPressed: () => bloc.add(DownloadButtonTapEvent()),
                            child: Row(
                              children: [
                                Text(AppLocalization.currentLocalization()
                                    .download),
                                const Gap(Dimens.space2xSmall),
                                const Icon(Icons.download)
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(Dimens.space3xMedium)
                  ],
                ),
                body: SafeArea(child: _MainContent(bloc: bloc)))));
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent({required this.bloc});

  final PDFViewerBloc bloc;

  @override
  Widget build(BuildContext context) {
    switch (bloc.state.state) {
      case ScreenState.loading:
        return const Center(child: AppLoader());
      case ScreenState.content:
        return PDFViewContent(
          file: bloc.state.file!,
        );
      default:
        return FullScreenError(
            message: bloc.state.errorMessage!,
            onRetryTap: () => bloc.add(OpenReportEvent()));
    }
  }
}

class PDFViewContent extends StatelessWidget {
  final File file;

  const PDFViewContent({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    return Platform.isWindows
        ? SfPdfViewer.file(file)
        : PDFView(
            filePath: file.path,
            enableSwipe: true,
            swipeHorizontal: true,
            autoSpacing: false,
            pageFling: false,
          );
  }
}
