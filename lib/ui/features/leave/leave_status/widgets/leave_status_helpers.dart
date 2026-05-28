import 'package:flutter/material.dart';

// ── Label widget ──────────────────────────────────────────────────────────────
class LeaveStatusLabel extends StatelessWidget {
  final String text;

  const LeaveStatusLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.bold,
      color: Color(0xFF9EADB7),
    ),
  );
}

// ── Leave Record model ────────────────────────────────────────────────────────
class LeaveRecord {
  final String id;
  final String employee;
  final String department;
  final String type;
  final String reason;
  final String remarks;
  String status;
  final DateTime requestDate;
  final DateTime startDate;
  final DateTime endDate;

  LeaveRecord({
    required this.id,
    required this.employee,
    required this.department,
    required this.type,
    required this.status,
    required this.requestDate,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.remarks = '',
  });
}

// ── Status style model ────────────────────────────────────────────────────────
class StatusStyle {
  final Color accent;
  final Color bg;

  const StatusStyle(this.accent, this.bg);
}