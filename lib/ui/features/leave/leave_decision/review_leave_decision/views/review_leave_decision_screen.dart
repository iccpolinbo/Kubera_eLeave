import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../../../data/services/auth_service.dart';
import '../../../../body/views/body_screen.dart';

// ── Leave model (adjust import path to wherever your LeaveRequest model lives) ──
// If you already have a LeaveRequest model, replace this with your import.
class LeaveRequest {
  final String id;
  final String employee;
  final String department;
  final String requestDate;
  final String leaveType;
  final String daysTaken;
  final String leaveDate;
  final String reason;
  final String remarks;
  String approvalStatus;

  LeaveRequest({
    required this.id,
    required this.employee,
    required this.department,
    required this.requestDate,
    required this.leaveType,
    required this.daysTaken,
    required this.leaveDate,
    required this.reason,
    required this.remarks,
    required this.approvalStatus, required String penalty, required String approvedDate, required String leaveRange, required String leavePeriod, required String status, required String position, required String empName,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> j) {
    String get(List<String> keys, [String fb = '']) {
      for (final k in keys) {
        if (j[k] != null && j[k].toString().isNotEmpty) return j[k].toString();
      }
      return fb;
    }

    String rawDate = get(['requestDate', 'request_date', 'createdDate', 'date']);
    if (rawDate.contains('T')) rawDate = rawDate.split('T').first;

    String rawLeaveDate = get(['leaveDate', 'leave_date', 'startDate']);
    if (rawLeaveDate.contains('T')) rawLeaveDate = rawLeaveDate.split('T').first;

    return LeaveRequest(
      id:             get(['id', 'leaveId', 'leave_id', 'no'], '-'),
      employee:       get(['empName', 'emp_name', 'employeeName', 'userName', 'name']),
      department:     get(['deptName', 'department', 'dept'], ''),
      requestDate:    rawDate.isEmpty ? '-' : rawDate,
      leaveType:      get(['leaveType', 'leave_type', 'type'], '-'),
      daysTaken:      get(['daysTaken', 'days_taken', 'duration', 'days'], '-'),
      leaveDate:      rawLeaveDate.isEmpty ? '-' : rawLeaveDate,
      reason:         get(['reason', 'description', 'remark', 'note'], '-'),
      remarks:        get(['remarks', 'remark2', 'adminRemark', 'comment'], ''),
      approvalStatus: get(['approvalStatus', 'approval_status', 'status', 'claimStatus'], 'Waiting'), penalty: '', approvedDate: '', leaveRange: '', leavePeriod: '', status: '', position: '', empName: '',
    );
  }
}

// ════════════════════════════════════════════════════════════════
// Leave Review Page
// ════════════════════════════════════════════════════════════════
class LeaveReviewPage extends StatefulWidget {
  final LeaveRequest leave;
  final VoidCallback? onUpdated;

  const LeaveReviewPage({super.key, required this.leave, this.onUpdated, required Map<String, dynamic> item});

  @override
  State<LeaveReviewPage> createState() => _LeaveReviewPageState();
}

class _LeaveReviewPageState extends State<LeaveReviewPage> {
  static const Color _primary   = Color(0xFF29ABE2);
  static const Color _surface   = Color(0xFFF8FAFD);
  static const Color _border    = Color(0xFFE4EAF2);
  static const Color _textDark  = Color(0xFF1E2A3B);
  static const Color _textMuted = Color(0xFF8C97A8);
  static const Color _green     = Color(0xFF22C55E);
  static const Color _red       = Color(0xFFEF4444);
  static const Color _amber     = Color(0xFFF59E0B);
  static const String _baseUrl  = 'https://www.icckh.com/app/dev/icc/eleave';

  late LeaveRequest _leave;

  List<_ApprovalStep> _steps      = [];
  bool _loadingSteps  = false;
  bool _penaltyApply  = false;
  bool _isSubmitting  = false;

  String? _selectedAction; // 'Approved' | 'Rejected'
  final TextEditingController _remarkCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _leave = widget.leave;
    _fetchApprovalSteps();
  }

  @override
  void dispose() {
    _remarkCtrl.dispose();
    super.dispose();
  }

  // ── Fetch approval steps ──────────────────────────────────────
  Future<void> _fetchApprovalSteps() async {
    setState(() => _loadingSteps = true);
    try {
      final token = await AuthService.getToken();
      final res = await http.get(
        Uri.parse('$_baseUrl/api/Module/Leave/GetLeaveApprovalSteps?leaveId=${_leave.id}'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final dynamic d = jsonDecode(res.body);
        final List<dynamic> list =
        d is List ? d : (d['data'] ?? d['steps'] ?? d['result'] ?? []);
        if (mounted) {
          setState(() =>
          _steps = list.map((s) => _ApprovalStep.fromJson(s)).toList());
        }
      } else {
        _buildFallbackSteps();
      }
    } catch (_) {
      _buildFallbackSteps();
    } finally {
      if (mounted) setState(() => _loadingSteps = false);
    }
  }

  void _buildFallbackSteps() {
    if (!mounted) return;
    setState(() {
      _steps = [
        _ApprovalStep(
          role: _leave.department.isNotEmpty ? _leave.department : 'Employee',
          label: 'Request',
          approvers: [_leave.employee],
          date: _leave.requestDate,
          status: 'approved',
        ),
        _ApprovalStep(
          role: 'General Manager',
          label: 'Pending',
          approvers: [],
          date: '',
          status: _leave.approvalStatus == 'Approved'
              ? 'approved'
              : _leave.approvalStatus == 'Rejected'
              ? 'rejected'
              : 'pending',
        ),
      ];
    });
  }

  // ── Submit decision ───────────────────────────────────────────
  Future<void> _submitDecision() async {
    if (_selectedAction == null) {
      _showSnack('Please select Approve or Reject first.', isError: true);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final token = await AuthService.getToken();
      final body = jsonEncode({
        'leaveId': _leave.id,
        'status':  _selectedAction,
        'remark':  _remarkCtrl.text.trim(),
      });

      final res = await http.post(
        Uri.parse('$_baseUrl/api/Module/Leave/ApproveLeave'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Content-Type':  'application/json',
          'Accept':        'application/json',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (res.statusCode == 200 ||
          res.statusCode == 201 ||
          res.statusCode == 204) {
        setState(() => _leave.approvalStatus = _selectedAction!);
        _showSnack(
          _selectedAction == 'Approved'
              ? 'Leave approved successfully.'
              : 'Leave rejected.',
          isError: false,
        );
        widget.onUpdated?.call();
        Navigator.pop(context, true);
      } else {
        _showSnack('Submission failed (${res.statusCode}).', isError: true);
      }
    } catch (_) {
      if (mounted) _showSnack('Connection failed.', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(
          isError ? Icons.error_outline : Icons.check_circle_outline,
          color: Colors.white, size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(fontSize: 13))),
      ]),
      backgroundColor: isError ? _red : _green,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(12),
    ));
  }

  // ════════════════════════════════════════════════════════════════
  // BUILD
  // ════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final canDecide = _steps.any((s) => s.status == 'pending');
    final isSettled = _leave.approvalStatus == 'Approved' ||
        _leave.approvalStatus == 'Rejected';

    return BodyPage(
      title: const Center(
        child: Text('LEAVE REVIEW',
            style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5)),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 22),
          onPressed: () =>
              Navigator.popUntil(context, (r) => r.isFirst),
        ),
        const SizedBox(width: 8),
      ],
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _idStatusRow(),
          const SizedBox(height: 14),
          _detailsCard(),
          const SizedBox(height: 14),
          _penaltyRow(),
          const SizedBox(height: 14),
          _approvalStepsCard(),
          const SizedBox(height: 14),
          if (canDecide && !isSettled) ...[
            _decisionCard(),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  // ── ID + Status row ───────────────────────────────────────────
  Widget _idStatusRow() {
    final sc = _statusColor(_leave.approvalStatus);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: _cardDeco(),
      child: Row(children: [
        const Icon(Icons.tag, size: 14, color: _textMuted),
        const SizedBox(width: 4),
        const Text('Leave ID:  ',
            style: TextStyle(fontSize: 13, color: _textMuted)),
        Text(_leave.id,
            style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: sc.withAlpha(26),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sc.withAlpha(76)),
          ),
          child: Text(_leave.approvalStatus,
              style: TextStyle(
                  color: sc, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ]),
    );
  }

  // ── Details card ──────────────────────────────────────────────
  Widget _detailsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(radius: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Employee
        _detailRow(
          Icons.person_outline,
          'Employee',
          '${_leave.employee}${_leave.department.isNotEmpty ? ' | ${_leave.department}' : ''}',
          valueColor: _primary,
          valueBold: true,
        ),
        // Request Date
        _requestDateRow(),
        // Leave Type
        _leaveTypeRow(_leave.leaveType),
        // Days Taken
        _detailRow(Icons.calendar_month_outlined, 'Days Taken', _leave.daysTaken),
        // Leave Date
        _detailRow(Icons.event_outlined, 'Leave Date', _leave.leaveDate),
        // Reason
        _detailRow(Icons.edit_note_outlined, 'Reason', _leave.reason),
        // Remarks
        const SizedBox(height: 6),
        const Text('Remarks:',
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _primary.withAlpha(8),
            borderRadius: BorderRadius.circular(10),
            border: Border(left: BorderSide(color: _primary, width: 3)),
          ),
          child: Text(
            _leave.remarks.isEmpty ? '—' : _leave.remarks,
            style: const TextStyle(fontSize: 13, color: _textDark),
          ),
        ),
      ]),
    );
  }

  Widget _requestDateRow() {
    // Shows date + a small "Xd ago" badge like the screenshot
    final ago = _daysAgo(_leave.requestDate);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.calendar_today_outlined, size: 15, color: _textMuted),
        const SizedBox(width: 10),
        const SizedBox(
          width: 100,
          child: Text('Request Date',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        ),
        Expanded(
          child: Row(children: [
            Text(_leave.requestDate,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _textDark)),
            if (ago.isNotEmpty) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: _primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(ago,
                    style: const TextStyle(
                        fontSize: 11,
                        color: _primary,
                        fontWeight: FontWeight.w600)),
              ),
            ],
            // Modify button (optional – remove if not needed)
            const Spacer(),
            GestureDetector(
              onTap: () {}, // hook up your modify action
              child: Row(children: const [
                Icon(Icons.edit_outlined, size: 13, color: _primary),
                SizedBox(width: 3),
                Text('Modify',
                    style: TextStyle(
                        fontSize: 12,
                        color: _primary,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  /// Returns a human-readable "Xd" label if the date is parseable.
  String _daysAgo(String dateStr) {
    try {
      // Handles "dd-MMM-yyyy" e.g. "21-May-2026"
      const months = {
        'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4,
        'may': 5, 'jun': 6, 'jul': 7, 'aug': 8,
        'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
      };
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final day   = int.tryParse(parts[0]);
        final month = months[parts[1].toLowerCase()];
        final year  = int.tryParse(parts[2]);
        if (day != null && month != null && year != null) {
          final d    = DateTime(year, month, day);
          final diff = DateTime.now().difference(d).inDays;
          if (diff >= 0) return '${diff}d';
        }
      }
      // Also try ISO yyyy-MM-dd
      final d    = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(d).inDays;
      if (diff >= 0) return '${diff}d';
    } catch (_) {}
    return '';
  }

  Widget _leaveTypeRow(String type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.label_outline, size: 15, color: _textMuted),
        const SizedBox(width: 10),
        const SizedBox(
          width: 100,
          child: Text('Leave Type',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4E4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(type,
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFEA580C),
                    fontWeight: FontWeight.bold)),
          ),
        ),
      ]),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value, {
        Color? valueColor,
        bool valueBold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 15, color: _textMuted),
        const SizedBox(width: 10),
        SizedBox(
          width: 100,
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        ),
        Expanded(
          child: Text(value,
              style: TextStyle(
                  fontSize: 13,
                  color: valueColor ?? _textDark,
                  fontWeight:
                  valueBold ? FontWeight.bold : FontWeight.normal)),
        ),
      ]),
    );
  }

  // ── Penalty row ───────────────────────────────────────────────
  Widget _penaltyRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: _cardDeco(),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: _amber.withAlpha(30),
              borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.warning_amber_rounded, color: _amber, size: 18),
        ),
        const SizedBox(width: 10),
        const Text('Penalty: ',
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        const Text('0 Day',
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: _red)),
        const Spacer(),
        const Text('Apply', style: TextStyle(fontSize: 12, color: _textMuted)),
        const SizedBox(width: 8),
        Switch(
          value: _penaltyApply,
          onChanged: (v) => setState(() => _penaltyApply = v),
          activeColor: _primary,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ]),
    );
  }

  // ── Approval steps card ───────────────────────────────────────
  Widget _approvalStepsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(radius: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: _primary.withAlpha(26),
                borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.thumb_up_outlined, size: 14, color: _primary),
          ),
          const SizedBox(width: 8),
          const Text('Approval Step',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
        ]),
        const SizedBox(height: 6),
        Divider(color: _border),
        const SizedBox(height: 8),
        if (_loadingSteps)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: _primary, strokeWidth: 2),
            ),
          )
        else
          ..._steps.asMap().entries.map((e) {
            final isLast = e.key == _steps.length - 1;
            return _buildStepRow(e.value, isLast);
          }),
      ]),
    );
  }

  Widget _buildStepRow(_ApprovalStep step, bool isLast) {
    Widget icon;
    Color lineColor = _border;

    switch (step.status) {
      case 'approved':
        icon = _stepIcon(_green, Icons.check_rounded);
        lineColor = _green.withAlpha(120);
        break;
      case 'rejected':
        icon = _stepIcon(_red, Icons.close_rounded);
        lineColor = _red.withAlpha(120);
        break;
      case 'pending':
        icon = _stepIcon(_primary, Icons.access_time_rounded);
        lineColor = _primary.withAlpha(100);
        break;
      default:
        icon = Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
              color: _surface,
              shape: BoxShape.circle,
              border: Border.all(color: _border)),
          child: const Center(
            child: Text('?',
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: _textMuted)),
          ),
        );
    }

    final isPending = step.status == 'pending';

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 46,
          child: Column(children: [
            icon,
            if (!isLast)
              Expanded(
                child: Container(
                  width: 2,
                  color: lineColor,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                ),
              ),
          ]),
        ),
        Expanded(
          child: Container(
            margin: EdgeInsets.only(bottom: isLast ? 0 : 14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isPending ? _primary.withAlpha(8) : _surface,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                    color: isPending ? _primary : Colors.transparent, width: 3),
                top:    BorderSide(color: _border),
                right:  BorderSide(color: _border),
                bottom: BorderSide(color: _border),
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(
                  step.status == 'approved'
                      ? Icons.check_circle_outline
                      : step.status == 'rejected'
                      ? Icons.cancel_outlined
                      : Icons.description_outlined,
                  size: 13,
                  color: isPending ? _primary : _textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_stepLabel(step.status)}:  ',
                  style: TextStyle(
                      fontSize: 12,
                      color: isPending ? _primary : _textMuted,
                      fontWeight: FontWeight.w600),
                ),
                Text(step.role,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isPending ? _primary : _textDark)),
              ]),
              const SizedBox(height: 6),
              if (step.approvers.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPending ? _primary.withAlpha(18) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: isPending ? _primary.withAlpha(60) : _border),
                  ),
                  child: Text('By: ${step.approvers.join(', ')}',
                      style: TextStyle(
                          fontSize: 11,
                          color: isPending ? _primary : _textDark,
                          fontWeight: FontWeight.w500)),
                ),
              if (step.date.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Date: ${step.date}',
                    style: const TextStyle(fontSize: 11, color: _textMuted)),
              ],
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _stepIcon(Color color, IconData iconData) {
    return Container(
      width: 34, height: 34,
      decoration: BoxDecoration(
          color: color.withAlpha(30),
          shape: BoxShape.circle,
          border: Border.all(color: color.withAlpha(100))),
      child: Icon(iconData, color: color, size: 18),
    );
  }

  String _stepLabel(String status) {
    switch (status) {
      case 'approved': return 'Approved';
      case 'rejected': return 'Rejected';
      case 'pending':  return 'Pending';
      default:         return 'Pending';
    }
  }

  // ── Decision card ─────────────────────────────────────────────
  Widget _decisionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(radius: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: _green.withAlpha(26),
                borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.check_circle_outline, size: 14, color: _green),
          ),
          const SizedBox(width: 8),
          const Text('Your Decision',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
        ]),
        const SizedBox(height: 14),
        const Text('Select an action',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: _textDark)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _actionButton('Approved', Icons.check, _green)),
          const SizedBox(width: 10),
          Expanded(child: _actionButton('Rejected', Icons.close, _red)),
        ]),
        const SizedBox(height: 14),
        const Text('Remarks',
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: _textDark)),
        const SizedBox(height: 8),
        TextField(
          controller: _remarkCtrl,
          maxLines: 4,
          style: const TextStyle(fontSize: 13, color: _textDark),
          decoration: InputDecoration(
            hintText: 'Write a note for your decision...',
            hintStyle: const TextStyle(fontSize: 13, color: _textMuted),
            filled: true, fillColor: _surface,
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _primary, width: 1.5)),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity, height: 46,
          child: ElevatedButton.icon(
            onPressed: _isSubmitting ? null : _submitDecision,
            icon: _isSubmitting
                ? const SizedBox(
                width: 18, height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send_rounded, size: 18, color: Colors.white),
            label: Text(
                _isSubmitting ? 'Submitting...' : 'Submit',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedAction == 'Rejected' ? _red : _primary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              disabledBackgroundColor: _primary.withAlpha(120),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _actionButton(String action, IconData icon, Color color) {
    final isSelected = _selectedAction == action;
    return GestureDetector(
      onTap: () =>
          setState(() => _selectedAction = isSelected ? null : action),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? color.withAlpha(20) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isSelected ? color : _border,
              width: isSelected ? 1.5 : 1),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 16, color: isSelected ? color : _textMuted),
          const SizedBox(width: 6),
          Text(
            action == 'Approved' ? 'Approve' : 'Reject',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : _textMuted),
          ),
        ]),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  BoxDecoration _cardDeco({double radius = 14}) => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: _border),
    boxShadow: [
      BoxShadow(
          color: Colors.black.withAlpha(6),
          blurRadius: 8,
          offset: const Offset(0, 2))
    ],
  );

  Color _statusColor(String s) {
    switch (s) {
      case 'Approved': return _green;
      case 'Rejected': return _red;
      default:         return _amber;
    }
  }
}

// ════════════════════════════════════════════════════════════════
// Approval Step model
// ════════════════════════════════════════════════════════════════
class _ApprovalStep {
  final String role;
  final String label;
  final List<String> approvers;
  final String date;
  final String status; // approved | rejected | pending | waiting

  _ApprovalStep({
    required this.role,
    required this.label,
    required this.approvers,
    required this.date,
    required this.status,
  });

  factory _ApprovalStep.fromJson(Map<String, dynamic> j) {
    String get(List<String> keys, [String fb = '']) {
      for (final k in keys) {
        if (j[k] != null && j[k].toString().isNotEmpty) return j[k].toString();
      }
      return fb;
    }

    final raw = j['approvers'] ?? j['users'] ?? j['by'] ?? [];
    List<String> approvers = [];
    if (raw is List) {
      approvers = raw.map((e) => e.toString()).toList();
    } else if (raw is String && raw.isNotEmpty) {
      approvers = [raw];
    }

    final rawStatus =
    get(['status', 'stepStatus'], 'waiting').toLowerCase();
    String status;
    if (rawStatus.contains('approv'))      status = 'approved';
    else if (rawStatus.contains('reject')) status = 'rejected';
    else if (rawStatus.contains('pending') ||
        rawStatus.contains('current')) status = 'pending';
    else                                   status = 'waiting';

    return _ApprovalStep(
      role:      get(['role', 'stepName', 'title']),
      label:     get(['label', 'action']),
      approvers: approvers,
      date:      get(['date', 'actionDate']),
      status:    status,
    );
  }
}