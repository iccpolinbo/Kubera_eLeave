import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../../data/services/auth_service.dart';
import '../../../../body/views/body_screen.dart';
import '../../../leave_request/edit_leave/views/edit_leave_screen.dart';


class LeaveReviewPage extends StatefulWidget {
  const LeaveReviewPage({super.key, required this.item});

  final Map<String, dynamic> item;

  @override
  State<LeaveReviewPage> createState() => _LeaveReviewPageState();
}

class _LeaveReviewPageState extends State<LeaveReviewPage> {
  static const _primary   = Color(0xFF29ABE2);
  static const _surface   = Color(0xFFF8FAFD);
  static const _border    = Color(0xFFE4EAF2);
  static const _textDark  = Color(0xFF1E2A3B);
  static const _textMuted = Color(0xFF8C97A8);
  static const _green     = Color(0xFF22C55E);
  static const _red       = Color(0xFFEF4444);
  static const _amber     = Color(0xFFF59E0B);

  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  late Map<String, dynamic> _item;

  List<_ApprovalStep> _steps = [];
  bool _loadingSteps = false;
  bool _penaltyApply = false;
  bool _isSubmitting = false;

  String? _selectedAction;
  final TextEditingController _remarkCtrl = TextEditingController();

  String get _status       => _item['status']?.toString()       ?? 'Pending';
  String get _id           => _item['id']?.toString()           ?? '—';
  String get _name         => _item['name']?.toString()         ?? '—';
  String get _role         => _item['role']?.toString()         ?? '—';
  String get _requestDate  => _item['requestDate']?.toString()  ?? '—';
  String get _leaveType    => _item['leaveType']?.toString()    ?? '—';
  String get _leavePeriod  => _item['leavePeriod']?.toString()  ?? '—';
  String get _leaveRange   => _item['leaveRange']?.toString()   ?? '—';
  String get _reason       => _item['reason']?.toString()       ?? '—';
  String get _remarks      => _item['remarks']?.toString()      ?? '';
  String get _penalty      => _item['penalty']?.toString()      ?? '0';
  String get _approvedDate => _item['approvedDate']?.toString() ?? '—';

  @override
  void initState() {
    super.initState();
    _item = Map<String, dynamic>.from(widget.item);
    _fetchApprovalSteps();
  }

  @override
  void dispose() {
    _remarkCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchApprovalSteps() async {
    setState(() => _loadingSteps = true);
    try {
      final token = await AuthService.getToken();
      final res = await http.get(
        Uri.parse('$_baseUrl/api/Module/Leave/GetLeaveApprovalSteps?leaveId=$_id'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final dynamic d = jsonDecode(res.body);
        final List<dynamic> list =
        d is List ? d : (d['data'] ?? d['steps'] ?? d['result'] ?? []);
        if (list.isEmpty) {
          _buildFallbackSteps();
        } else {
          if (mounted) {
            setState(() =>
            _steps = list.map((s) => _ApprovalStep.fromJson(s)).toList());
          }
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
          role: _role.isNotEmpty ? _role : 'Department',
          label: 'Request',
          approvers: [_name],
          date: _requestDate,
          status: 'approved',
        ),
        _ApprovalStep(
          role: 'Supervisor',
          label: 'Review',
          approvers: [],
          date: '',
          status: _status == 'Approved'
              ? 'approved'
              : _status == 'Rejected'
              ? 'rejected'
              : 'pending',
        ),
        _ApprovalStep(
          role: 'HR Manager',
          label: 'Final Approval',
          approvers: [],
          date: '',
          status: _status == 'Approved' ? 'approved' : 'waiting',
        ),
      ];
    });
  }

  Future<void> _submitDecision() async {
    if (_selectedAction == null) {
      _showSnack('Please select Approve or Reject first.', isError: true);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final token = await AuthService.getToken();
      final res = await http.post(
        Uri.parse('$_baseUrl/api/Module/Leave/ApproveLeave'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'leaveId': _id,
          'status': _selectedAction,
          'remark': _remarkCtrl.text.trim(),
        }),
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (res.statusCode == 200 ||
          res.statusCode == 201 ||
          res.statusCode == 204) {
        setState(() => _item['status'] = _selectedAction!);
        _showSnack(
          _selectedAction == 'Approved' ? 'Leave approved.' : 'Leave rejected.',
          isError: false,
        );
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
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(fontSize: 13))),
      ]),
      backgroundColor: isError ? _red : _green,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(12),
    ));
  }

  Future<void> _openEditPage() async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditLeavePage(leaveId: _id, item: _item),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _item = Map<String, dynamic>.from(updated));
      _fetchApprovalSteps();
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isSettled = _status == 'Approved' || _status == 'Rejected';
    final canDecide = _steps.any((s) => s.status == 'pending');

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE REVIEW',
          style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: Colors.white, size: 20),
          onPressed: _openEditPage,
        ),
        const SizedBox(width: 4),
      ],
      // ── Same pattern as ExpenseClaimPage ─────────────────────────────────
      child: SafeArea(
        top: false,
        bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft:  Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            // Fills full height with grey — stays fixed so the blue
            // BodyPage header never shows through when cards scroll up
            color: const Color(0xFFF5F7FB),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBar(),
                  const SizedBox(height: 14),
                  _buildMainInfoCard(),
                  const SizedBox(height: 14),
                  _buildPenaltyRow(),
                  const SizedBox(height: 14),
                  _buildApprovalStepsCard(),
                  const SizedBox(height: 14),
                  if (canDecide && !isSettled) ...[
                    _buildDecisionCard(),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Widgets ───────────────────────────────────────────────────────────────
  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Row(children: [
          const Icon(Icons.tag, size: 14, color: _textMuted),
          const SizedBox(width: 4),
          const Text('Leave ID:  ',
              style: TextStyle(fontSize: 13, color: _textMuted)),
          Text(_id,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        ]),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: _statusColor(_status).withAlpha(26),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _statusColor(_status).withAlpha(76)),
          ),
          child: Text(_status,
              style: TextStyle(
                  color: _statusColor(_status),
                  fontWeight: FontWeight.bold,
                  fontSize: 12)),
        ),
      ]),
    );
  }

  Widget _buildMainInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _detailRow(Icons.person_outline, 'Employee',
            '$_name${_role.isNotEmpty ? ' | $_role' : ''}'),
        _detailRow(Icons.calendar_today_outlined, 'Request Date', _requestDate),
        _leaveTypeRow(_leaveType),
        _detailRow(Icons.date_range_outlined, 'Leave Dates', _leaveRange),
        _detailRow(Icons.hourglass_bottom, 'Days Taken', _leavePeriod),
        _detailRow(Icons.comment_outlined, 'Reason', _reason),
        if (_status == 'Approved')
          _detailRow(Icons.check_circle_outline, 'Approved Date', _approvedDate),
        if (_remarks.isNotEmpty) ...[
          const SizedBox(height: 10),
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
            child: Text(_remarks,
                style: const TextStyle(fontSize: 13, color: _textDark)),
          ),
        ],
      ]),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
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
                style: const TextStyle(fontSize: 13, color: _textDark))),
      ]),
    );
  }

  Widget _leaveTypeRow(String type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.category_outlined, size: 15, color: _textMuted),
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
              color: const Color(0xFFFEE2CC),
              borderRadius: BorderRadius.circular(6),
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

  Widget _buildPenaltyRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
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
        Text('$_penalty Day',
            style: const TextStyle(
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

  Widget _buildApprovalStepsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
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
            final i    = e.key;
            final step = e.value;
            return _buildStepRow(step, i == _steps.length - 1);
          }),
      ]),
    );
  }

  Widget _buildStepRow(_ApprovalStep step, bool isLast) {
    Widget icon;
    Color lineColor = _border;

    switch (step.status) {
      case 'approved':
        icon = Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
              color: _green.withAlpha(30), shape: BoxShape.circle,
              border: Border.all(color: _green.withAlpha(100))),
          child: const Icon(Icons.check_rounded, color: _green, size: 18),
        );
        lineColor = _green.withAlpha(120);
        break;
      case 'rejected':
        icon = Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
              color: _red.withAlpha(30), shape: BoxShape.circle,
              border: Border.all(color: _red.withAlpha(100))),
          child: const Icon(Icons.close_rounded, color: _red, size: 18),
        );
        lineColor = _red.withAlpha(120);
        break;
      case 'pending':
        icon = Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
              color: _primary.withAlpha(30), shape: BoxShape.circle,
              border: Border.all(color: _primary.withAlpha(100))),
          child: const Icon(Icons.access_time_rounded, color: _primary, size: 18),
        );
        lineColor = _primary.withAlpha(100);
        break;
      default:
        icon = Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
              color: _surface, shape: BoxShape.circle,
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
                  width: 2, color: lineColor,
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
                left:   BorderSide(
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
                Text('${_stepLabel(step.status)}:  ',
                    style: TextStyle(
                        fontSize: 12,
                        color: isPending ? _primary : _textMuted,
                        fontWeight: FontWeight.w600)),
                Text(step.role,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isPending ? _primary : _textDark)),
              ]),
              const SizedBox(height: 6),
              if (step.approvers.isNotEmpty && step.approvers.first.isNotEmpty)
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

  String _stepLabel(String status) {
    switch (status) {
      case 'approved': return 'Approved';
      case 'rejected': return 'Rejected';
      case 'pending':  return 'Pending';
      default:         return 'Waiting';
    }
  }

  Widget _buildDecisionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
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
      onTap: () => setState(() => _selectedAction = isSelected ? null : action),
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

  Color _statusColor(String s) {
    switch (s) {
      case 'Approved': return _green;
      case 'Rejected': return _red;
      default:         return _amber;
    }
  }
}

// ── Approval Step model ───────────────────────────────────────────────────────
class _ApprovalStep {
  final String       role, label, date, status;
  final List<String> approvers;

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

    final rawStatus = get(['status', 'stepStatus'], 'waiting').toLowerCase();
    String status;
    if      (rawStatus.contains('approv'))                          status = 'approved';
    else if (rawStatus.contains('reject'))                          status = 'rejected';
    else if (rawStatus.contains('pending') || rawStatus.contains('current')) status = 'pending';
    else                                                            status = 'waiting';

    return _ApprovalStep(
      role:      get(['role', 'stepName', 'title']),
      label:     get(['label', 'action']),
      approvers: approvers,
      date:      get(['date', 'actionDate']),
      status:    status,
    );
  }
}