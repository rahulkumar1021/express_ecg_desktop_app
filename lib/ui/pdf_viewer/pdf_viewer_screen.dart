import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_base_architecture_plugin/imports/core_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/dart_package_imports.dart';
import 'package:flutter_base_architecture_plugin/imports/extension_imports.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:gap/gap.dart';
import 'package:printing/printing.dart';

import '../../bloc/pdf_viewer/pdf_viewer_bloc.dart';
import '../../bloc/pdf_viewer/pdf_viewer_contract.dart';
import '../../core/utils/transition_duration.dart';
import '../../core/utils/utils_import.dart';
import '../common/app_inkwell.dart';
import '../common/app_loader.dart';
import '../common/app_toast.dart';
import '../common/common_app_bar.dart';
import '../full_screen_error/full_screen_error.dart';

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
                            visible: bloc.state.file != null &&
                                Platform.isWindows,
                            child: AppInkWell(
                                onTap: () => bloc.add(PrintButtonTapEvent()),
                                child: const Icon(
                                  Icons.print,
                                  color: AppColors.primaryBlue1,
                                ))),
                        const Gap(Dimens.space3xMedium),
                        Visibility(
                            visible: bloc.state.file != null,
                            child: AppInkWell(
                                onTap: () =>
                                    bloc.add(DownloadButtonTapEvent()),
                                child: const Icon(Icons.download))),
                        const Gap(Dimens.space3xMedium),
                        Visibility(
                          visible: bloc.state.file != null &&
                              !Platform.isWindows,
                          child: IconButton(
                            icon: const Icon(Icons.share,
                                color: AppColors.black),
                            onPressed: () => bloc.add(ShareButtonTapEvent()),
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
        return PDFViewContent(file: bloc.state.file!);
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
    // On Windows: render PDF pages as Flutter images using Printing.raster().
    // This uses PDFium internally and produces plain Uint8List images with
    // zero native window handles — so closing the screen or printing never
    // causes a crash. SfPdfViewer is removed from Windows entirely because
    // its DirectX/GDI resources get corrupted after the print dialog runs.
    if (Platform.isWindows) {
      return _WindowsPdfImageViewer(file: file);
    }

    return PDFView(
      filePath: file.path,
      enableSwipe: true,
      swipeHorizontal: true,
      autoSpacing: false,
      pageFling: false,
    );
  }
}

/// Renders each PDF page as a Flutter [Image.memory] widget using
/// [Printing.raster()]. Works entirely in Dart — no native renderer
/// is held open, so closing the screen or printing never causes a crash.
class _WindowsPdfImageViewer extends StatefulWidget {
  final File file;

  const _WindowsPdfImageViewer({required this.file});

  @override
  State<_WindowsPdfImageViewer> createState() => _WindowsPdfImageViewerState();
}

class _WindowsPdfImageViewerState extends State<_WindowsPdfImageViewer> {
  late Future<List<Uint8List>> _pagesFuture;

  @override
  void initState() {
    super.initState();
    _pagesFuture = _rasterPages();
  }

  Future<List<Uint8List>> _rasterPages() async {
    final bytes = await widget.file.readAsBytes();
    final pages = <Uint8List>[];
    await for (final page in Printing.raster(bytes, dpi: 150)) {
      pages.add(await page.toPng());
    }
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Uint8List>>(
      future: _pagesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppLoader(),
                SizedBox(height: 12),
                Text('Loading PDF...'),
              ],
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text(
              'Could not load PDF: ${snapshot.error ?? "No pages found"}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final pages = snapshot.data!;

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          itemCount: pages.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            return Card(
              elevation: 2,
              margin: EdgeInsets.zero,
              child: Image.memory(
                pages[index],
                fit: BoxFit.fitWidth,
                gaplessPlayback: true,
              ),
            );
          },
        );
      },
    );
  }
}