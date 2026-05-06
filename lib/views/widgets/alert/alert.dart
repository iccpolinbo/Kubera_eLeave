import 'package:flutter/material.dart';

enum AlertType { success, error, warning, info, confirm }

class AppAlert {
  static Future<void> show(
      BuildContext context, {
        required AlertType type,
        required String message,
        String? confirmText,
        String? cancelText,
        VoidCallback? onConfirm,
        VoidCallback? onCancel,
      }) {
    final config = _getConfig(type);
    return showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (_) => _AlertDialog(
        config: config,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }

  static _AlertConfig _getConfig(AlertType type) {
    switch (type) {
      case AlertType.success:
        return _AlertConfig(
          icon: Icons.check_rounded,
          iconColor: const Color(0xFF639922),
          iconBg: const Color(0xFFEAF3DE),
          titleColor: const Color(0xFF27500A),
          buttonColor: const Color(0xFF639922),
          title: 'Request submitted!',
        );
      case AlertType.error:
        return _AlertConfig(
          icon: Icons.close_rounded,
          iconColor: const Color(0xFFE24B4A),
          iconBg: const Color(0xFFFCEBEB),
          titleColor: const Color(0xFF791F1F),
          buttonColor: const Color(0xFFE24B4A),
          title: 'Something went wrong',
          showCancel: true,
          confirmLabel: 'Try again',
        );
      case AlertType.warning:
        return _AlertConfig(
          icon: Icons.warning_amber_rounded,
          iconColor: const Color(0xFFBA7517),
          iconBg: const Color(0xFFFAEEDA),
          titleColor: const Color(0xFF633806),
          buttonColor: const Color(0xFFBA7517),
          title: 'Are you sure?',
          showCancel: true,
          confirmLabel: 'Continue',
        );
      case AlertType.info:
        return _AlertConfig(
          icon: Icons.info_outline_rounded,
          iconColor: const Color(0xFF378ADD),
          iconBg: const Color(0xFFE6F1FB),
          titleColor: const Color(0xFF0C447C),
          buttonColor: const Color(0xFF378ADD),
          title: 'Did you know?',
          confirmLabel: 'Got it',
        );
      case AlertType.confirm:
        return _AlertConfig(
          icon: Icons.help_outline_rounded,
          iconColor: const Color(0xFF7F77DD),
          iconBg: const Color(0xFFEEEDFE),
          titleColor: const Color(0xFF3C3489),
          buttonColor: const Color(0xFF7F77DD),
          title: 'Sign out?',
          showCancel: true,
          confirmLabel: 'Sign out',
        );
    }
  }
}

class _AlertConfig {
  final IconData icon;
  final Color iconColor, iconBg, titleColor, buttonColor;
  final String title;
  final bool showCancel;
  final String confirmLabel;

  _AlertConfig({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.titleColor,
    required this.buttonColor,
    required this.title,
    this.showCancel = false,
    this.confirmLabel = 'Done',
  });
}

class _AlertDialog extends StatelessWidget {
  final _AlertConfig config;
  final String message;
  final String? confirmText, cancelText;
  final VoidCallback? onConfirm, onCancel;

  const _AlertDialog({
    required this.config,
    required this.message,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ──────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: config.iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(config.icon, color: config.iconColor, size: 30),
                ),
                const SizedBox(height: 14),
                Text(
                  config.title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: config.titleColor,
                  ),
                ),
              ],
            ),
          ),
          // ── Message ──────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF7A8694),
                height: 1.6,
              ),
            ),
          ),
          const Divider(height: 1, thickness: 0.5, color: Color(0xFFECEFF3)),
          // ── Buttons ──────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (config.showCancel) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF7A8694),
                        side: const BorderSide(color: Color(0xFFECEFF3)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onCancel?.call();
                      },
                      child: Text(cancelText ?? 'Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: config.buttonColor,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      onConfirm?.call();
                    },
                    child: Text(
                      confirmText ?? config.confirmLabel,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}