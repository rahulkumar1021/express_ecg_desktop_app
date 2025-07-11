import 'package:flutter/material.dart';
import 'package:flutter_express_ecg_desktop_app/ui/common/common_app_bar.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../api/api_names.dart';

import '../../core/utils/enum.dart';
import '../../localization/app_localization.dart';
import '../common/express_ecg_spinner_loader.dart';

class WebViewScreen extends StatefulWidget {
  final WebViewType webViewType;
  final String videoURL;

  const WebViewScreen({
    required this.webViewType,
    super.key,
    required this.videoURL,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  WebViewStatus stackIndex = WebViewStatus.loading;
  InAppWebViewController? webViewController;

  InAppWebViewSettings settings = InAppWebViewSettings(
    javaScriptEnabled: true,
    useShouldOverrideUrlLoading: true,
    mediaPlaybackRequiresUserGesture: false,
    allowsInlineMediaPlayback: true,
    supportZoom: true,
    verticalScrollBarEnabled: true,
    horizontalScrollBarEnabled: true,
    disableVerticalScroll: false,
    disableHorizontalScroll: false,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(title: _title),
      body: SafeArea(
        child: IndexedStack(
          index: stackIndex.index,
          children: [
            InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri(_url)),
                initialSettings: settings,
                onWebViewCreated: (controller) =>
                    webViewController = controller,
                onLoadStart: (controller, url) =>
                    setState(() => stackIndex = WebViewStatus.loading),
                onLoadStop: (controller, url) =>
                    setState(() => stackIndex = WebViewStatus.finished),
                onReceivedError: (controller, request, error) {
                  setState(() => stackIndex = WebViewStatus.finished);
                  _showErrorDialog(error.description);
                },
                onReceivedHttpError: (controller, request, errorResponse) {
                  setState(() => stackIndex = WebViewStatus.finished);
                  _showErrorDialog('HTTP Error: ${errorResponse.statusCode}');
                },
                shouldOverrideUrlLoading:
                    (controller, navigationAction) async =>
                        NavigationActionPolicy.ALLOW,
                onPermissionRequest: (controller, permissionRequest) async =>
                    PermissionResponse(
                      resources: permissionRequest.resources,
                      action: PermissionResponseAction.GRANT,
                    )),
            stackIndex == WebViewStatus.finished
                ? Container()
                : const ExpressEcgSpinnerLoader(),
          ],
        ),
      ),
    );
  }

  String get _url {
    switch (widget.webViewType) {
      case WebViewType.poweredBy:
        return Apis.companyWebsite;
      case WebViewType.tutorials:
        return widget.videoURL;
    }
  }

  String get _title {
    switch (widget.webViewType) {
      case WebViewType.poweredBy:
        return AppLocalization.currentLocalization().poweredBy;
      case WebViewType.tutorials:
        return '';
    }
  }

  void _showErrorDialog(String error) => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed to load page: $error'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalization.currentLocalization().ok),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _reloadWebView();
              },
              child: Text(AppLocalization.currentLocalization().retry),
            ),
          ],
        ),
      );

  void _reloadWebView() {
    webViewController?.reload();
    setState(() => stackIndex = WebViewStatus.loading);
  }

  @override
  void dispose() {
    webViewController?.dispose();
    super.dispose();
  }
}
