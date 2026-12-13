import 'package:flutter/material.dart';

enum AppDialogType {
  success,
  error,
  warning,
  info,
}

class AppDialog {
  static void show({
    required BuildContext context,
    required String title,
    required String message,
    IconData? icon,
    AppDialogType type = AppDialogType.success,
    Color? primaryColor,
    String buttonText = 'Selesai',
    VoidCallback? onConfirm,
    Widget? customContent,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = primaryColor ?? const Color(0xFF006D66);
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final subTextColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    Color themeColor;
    Color iconBgColor;
    IconData resolvedIcon;

    switch (type) {
      case AppDialogType.success:
        themeColor = primary;
        iconBgColor = primary.withOpacity(0.10);
        resolvedIcon = icon ?? Icons.check_circle_rounded;
        break;
      case AppDialogType.error:
        themeColor = const Color(0xFFEF4444);
        iconBgColor = const Color(0xFFFEE2E2);
        resolvedIcon = icon ?? Icons.error_outline_rounded;
        break;
      case AppDialogType.warning:
        themeColor = const Color(0xFFF59E0B);
        iconBgColor = const Color(0xFFFEF3C7);
        resolvedIcon = icon ?? Icons.warning_amber_rounded;
        break;
      case AppDialogType.info:
        themeColor = const Color(0xFF0284C7);
        iconBgColor = const Color(0xFFE0F2FE);
        resolvedIcon = icon ?? Icons.info_outline_rounded;
        break;
    }

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 340),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: themeColor.withOpacity(0.14),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: themeColor.withOpacity(0.18),
                width: 1.5,
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Glowing Icon ring
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      resolvedIcon,
                      color: themeColor,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: textColor,
                      letterSpacing: -0.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13,
                      height: 1.45,
                      color: subTextColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (customContent != null) ...[
                    const SizedBox(height: 14),
                    customContent,
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        onConfirm?.call();
                      },
                      child: Text(
                        buttonText,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static void showSuccess({
    required BuildContext context,
    required String title,
    required String message,
    IconData? icon,
    Color? primaryColor,
    String buttonText = 'Selesai',
    VoidCallback? onConfirm,
    Widget? customContent,
  }) =>
      show(
        context: context,
        title: title,
        message: message,
        icon: icon ?? Icons.check_circle_rounded,
        type: AppDialogType.success,
        primaryColor: primaryColor,
        buttonText: buttonText,
        onConfirm: onConfirm,
        customContent: customContent,
      );

  static void showError({
    required BuildContext context,
    required String title,
    required String message,
    IconData? icon,
    String buttonText = 'Tutup',
    VoidCallback? onConfirm,
  }) =>
      show(
        context: context,
        title: title,
        message: message,
        icon: icon ?? Icons.error_outline_rounded,
        type: AppDialogType.error,
        buttonText: buttonText,
        onConfirm: onConfirm,
      );

  static void showWarning({
    required BuildContext context,
    required String title,
    required String message,
    IconData? icon,
    String buttonText = 'Mengerti',
    VoidCallback? onConfirm,
  }) =>
      show(
        context: context,
        title: title,
        message: message,
        icon: icon ?? Icons.warning_amber_rounded,
        type: AppDialogType.warning,
        buttonText: buttonText,
        onConfirm: onConfirm,
      );
}
