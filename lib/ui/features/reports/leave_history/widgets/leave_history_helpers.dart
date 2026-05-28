import 'package:flutter/material.dart';

// ── Label widget ──────────────────────────────────────────────────────────────
class LeaveHistoryLabel extends StatelessWidget {
  final String text;

  const LeaveHistoryLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF9EADB7),
      ),
    );
  }
}

// ── Status style model ────────────────────────────────────────────────────────
class LeaveHistoryStatusStyle {
  final Color color;
  final Color bg;
  final IconData icon;

  const LeaveHistoryStatusStyle(this.color, this.bg, this.icon);
}