import 'dart:async';

import 'package:flutter/material.dart';

void showToast(
  Widget child,
  BuildContext context, {
  Duration? duration,
  EdgeInsets? margin,
  EdgeInsets? padding,
  ShapeBorder? shape,
}) {
  final overlay = Overlay.of(context);
  final OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) =>
          Center(child: Material(color: Colors.transparent, child: child)));

  overlay.insert(overlayEntry);
  Timer(duration ?? const Duration(seconds: 1), () => overlayEntry.remove());
}
