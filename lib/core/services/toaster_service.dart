import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../router/app_router.dart';

final toasterServiceProvider = Provider<ToasterService>((ref) {
  return ToasterService();
});

class _ToastWidget extends StatelessWidget {
  const _ToastWidget({
    required this.message,
    required this.color,
    required this.onClose,
  });

  final String message;
  final Color color;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final paddingTop = MediaQuery.of(context).padding.top;
    return Positioned(
      top: paddingTop + 8,
      left: 16,
      right: 16,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        color: color,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onClose,
                  borderRadius: BorderRadius.circular(16),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ToasterService {
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  void showError(String message, {Duration? duration}) {
    _show(message, Colors.red.shade600, duration: duration);
  }

  void showSuccess(String message, {Duration? duration}) {
    _show(message, Colors.green.shade600, duration: duration);
  }

  void _show(String message, Color color, {Duration? duration}) {
    final toastDuration = duration ?? const Duration(seconds: 30);

    // Use root navigator overlay to show at top, above everything
    final rootNavigator = rootNavigatorKey.currentState;
    if (rootNavigator != null) {
      final overlay = rootNavigator.overlay;
      if (overlay != null) {
        late final OverlayEntry overlayEntry;
        void closeToast() {
          if (overlayEntry.mounted) {
            overlayEntry.remove();
          }
        }

        overlayEntry = OverlayEntry(
          maintainState: false,
          opaque: false,
          builder: (context) => _ToastWidget(
            message: message,
            color: color,
            onClose: closeToast,
          ),
        );
        overlay.insert(overlayEntry);

        // Auto-remove after specified duration
        Future.delayed(toastDuration, () {
          if (overlayEntry.mounted) {
            overlayEntry.remove();
          }
        });
        return;
      }
    }

    // Fallback to messenger key
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => messenger.hideCurrentSnackBar(),
              borderRadius: BorderRadius.circular(16),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: toastDuration,
      ),
    );
  }
}

