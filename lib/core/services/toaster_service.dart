import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final toasterServiceProvider = Provider<ToasterService>((ref) {
  return ToasterService();
});

class ToasterService {
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  void showError(String message) {
    _show(message, Colors.red.shade600);
  }

  void showSuccess(String message) {
    _show(message, Colors.green.shade600);
  }

  void _show(String message, Color color) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

