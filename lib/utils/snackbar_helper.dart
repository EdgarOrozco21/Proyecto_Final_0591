import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

/// Utilidad para mostrar SnackBars consistentes en toda la app.
class SnackBarHelper {
  SnackBarHelper._();

  /// SnackBar de éxito (verde).
  static void showSuccess(BuildContext context, String message) {
    _show(context, message, AppTheme.ingresosGreen, Icons.check_circle_rounded);
  }

  /// SnackBar de error (rojo).
  static void showError(BuildContext context, String message) {
    _show(context, message, AppTheme.gastosRed, Icons.error_rounded);
  }

  /// SnackBar informativo (azul).
  static void showInfo(BuildContext context, String message) {
    _show(context, message, AppTheme.primaryBlue, Icons.info_rounded);
  }

  /// SnackBar de advertencia (ámbar).
  static void showWarning(BuildContext context, String message) {
    _show(context, message, AppTheme.balanceAmber, Icons.warning_rounded);
  }

  static void _show(
      BuildContext context, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        elevation: 6,
      ),
    );
  }
}
