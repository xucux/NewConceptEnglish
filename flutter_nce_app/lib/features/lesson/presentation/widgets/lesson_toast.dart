import 'dart:async';

import 'package:flutter/material.dart';

OverlayEntry? _activeToastEntry;

/// 轻提示：显示在根 Overlay 顶层（盖住底部弹层），1.6s 后自动消失。
/// 用 StatefulWidget 持有定时器，退出页面/测试销毁 Overlay 时自动取消，避免悬挂 Timer。
void showLessonToast(BuildContext context, String message) {
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  final OverlayEntry? previous = _activeToastEntry;
  if (previous != null && previous.mounted) {
    previous.remove();
  }
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (BuildContext context) => _ToastView(
      message: message,
      onDismissed: () {
        if (entry.mounted) entry.remove();
        if (identical(_activeToastEntry, entry)) _activeToastEntry = null;
      },
    ),
  );
  _activeToastEntry = entry;
  overlay.insert(entry);
}

class _ToastView extends StatefulWidget {
  const _ToastView({required this.message, required this.onDismissed});

  final String message;
  final VoidCallback onDismissed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), _dismiss);
  }

  void _dismiss() {
    _timer?.cancel();
    _timer = null;
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 20,
      right: 20,
      bottom: 132,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: Colors.black.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                widget.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
