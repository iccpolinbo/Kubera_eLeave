import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../../../data/services/auth_service.dart';
import '../../../../body/views/body_screen.dart';

import '../../../onside_report/views/onside_report_screen.dart';
import '../../edit_expense_claim/views/edit_expense_claim.dart' as edit_page;
import '../../views/expense_claim_report_screen.dart';

class ExpenseReviewPage extends StatefulWidget {
  final ExpenseClaim claim;
  final VoidCallback? onUpdated;

  const ExpenseReviewPage({super.key, required this.claim, this.onUpdated});

  @override
  State<ExpenseReviewPage> createState() => _ExpenseReviewPageState();
}

class _ExpenseReviewPageState extends State<ExpenseReviewPage> {
  static const Color _primary   = Color(0xFF29ABE2);
  static const Color _surface   = Color(0xFFF8FAFD);
  static const Color _border    = Color(0xFFE4EAF2);
  static const Color _textDark  = Color(0xFF1E2A3B);
  static const Color _textMuted = Color(0xFF8C97A8);
  static const Color _green     = Color(0xFF22C55E);
  static const Color _red       = Color(0xFFEF4444);
  static const Color _amber     = Color(0xFFF59E0B);
  static const String _baseUrl  = 'https://www.icckh.com/app/dev/icc/eleave';

  late ExpenseClaim _claim;

  List<_ApprovalStep> _steps        = [];
  bool _loadingSteps  = false;
  bool _penaltyApply  = false;
  bool _isSubmitting  = false;

  String? _selectedAction;
  final TextEditingController _remarkCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _claim = widget.claim;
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
        Uri.parse('$_baseUrl/api/Module/Expense/GetExpenseApprovalSteps?expenseId=${_claim.id}'),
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
          role: 'Developer', label: 'Request',
          approvers: [_claim.employee], date: _claim.expenseDate,
          status: 'approved',
        ),
        _ApprovalStep(
          role: 'Senior Developer', label: 'Pending',
          approvers: [], date: '',
          status: _claim.approvalStatus == 'Approved'
              ? 'approved'
              : _claim.approvalStatus == 'Rejected'
              ? 'rejected'
              : 'pending',
        ),
        _ApprovalStep(
          role: 'Head of Developer', label: 'Pending',
          approvers: [], date: '',
          status: _claim.approvalStatus == 'Approved' ? 'approved' : 'waiting',
        ),
      ];
    });
  }

  // ── Open edit page, await updated ExpenseClaim back ──────────────────────
  Future<void> _openEditPage() async {
    final result = await Navigator.push<ExpenseClaim>(
      context,
      MaterialPageRoute(
        builder: (_) => edit_page.EditExpenseClaimPage(
          claim: _claim,
          onUpdated: () {
            widget.onUpdated?.call();
          },
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() => _claim = result);
      _fetchApprovalSteps();
      widget.onUpdated?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Claim updated successfully'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _submitDecision() async {
    if (_selectedAction == null) {
      _showSnack('Please select Approve or Reject first.', isError: true);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final token = await AuthService.getToken();
      final body  = jsonEncode({
        'expenseId': _claim.id,
        'status':    _selectedAction,
        'remark':    _remarkCtrl.text.trim(),
      });

      final res = await http.post(
        Uri.parse('$_baseUrl/api/Module/Expense/ApproveExpense'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Content-Type':  'application/json',
          'Accept':        'application/json',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (!mounted) return;

      if (res.statusCode == 200 || res.statusCode == 201 || res.statusCode == 204) {
        setState(() => _claim.approvalStatus = _selectedAction!);
        _showSnack(
          _selectedAction == 'Approved' ? 'Expense approved.' : 'Expense rejected.',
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

  // ── Attachment helpers ────────────────────────────────────────────────────
  bool _isImageFile(String name) {
    final ext = name.toLowerCase();
    return ext.endsWith('.jpg') || ext.endsWith('.jpeg') ||
        ext.endsWith('.png') || ext.endsWith('.gif')  ||
        ext.endsWith('.webp');
  }

  IconData _attachmentIcon(String name) {
    final ext = name.toLowerCase();
    if (ext.endsWith('.pdf'))                          return Icons.picture_as_pdf_outlined;
    if (ext.endsWith('.doc') || ext.endsWith('.docx')) return Icons.description_outlined;
    if (ext.endsWith('.xls') || ext.endsWith('.xlsx')) return Icons.table_chart_outlined;
    if (_isImageFile(name))                            return Icons.image_outlined;
    return Icons.attach_file_outlined;
  }

  Color _attachmentColor(String name) {
    final ext = name.toLowerCase();
    if (ext.endsWith('.pdf'))                          return Colors.red;
    if (ext.endsWith('.doc') || ext.endsWith('.docx')) return const Color(0xFF1A73E8);
    if (ext.endsWith('.xls') || ext.endsWith('.xlsx')) return const Color(0xFF00897B);
    if (_isImageFile(name))                            return const Color(0xFF8E24AA);
    return _primary;
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final sc        = _statusColor(_claim.approvalStatus);
    final canDecide = _steps.any((s) => s.status == 'pending');
    final isSettled = _claim.approvalStatus == 'Approved' ||
        _claim.approvalStatus == 'Rejected';

    return BodyPage(
      title: const Center(
        child: Text(
          'EXPENSE REVIEW',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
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
      child: SafeArea(
        top: false,
        bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            // This Container fills the FULL remaining height with grey —
            // it stays fixed so the blue BodyPage header never shows through
            // when cards scroll up. Only the SingleChildScrollView moves.
            color: const Color(0xFFF5F7FB),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _idStatusRow(sc),
                    const SizedBox(height: 14),
                    _detailsCard(),
                    const SizedBox(height: 14),
                    _penaltyRow(),
                    const SizedBox(height: 14),
                    _approvalStepsCard(),
                    const SizedBox(height: 14),
                    if (canDecide && !isSettled) ...[
                      _decisionCard(),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _idStatusRow(Color sc) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(6),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Row(children: [
          const Icon(Icons.tag, size: 14, color: _textMuted),
          const SizedBox(width: 4),
          const Text('Expense ID:  ',
              style: TextStyle(fontSize: 13, color: _textMuted)),
          Text(_claim.id,
              style: const TextStyle(fontSize: 13,
                  fontWeight: FontWeight.bold, color: _textDark)),
        ]),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: _statusColor(_claim.approvalStatus).withAlpha(26),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _statusColor(_claim.approvalStatus).withAlpha(76)),
          ),
          child: Text(_claim.approvalStatus,
              style: TextStyle(
                  color: _statusColor(_claim.approvalStatus),
                  fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ]),
    );
  }

  Widget _detailsCard() {
    final hasAttachment = _claim.attachment.isNotEmpty && _claim.attachment != '-';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(6),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _detailRow(Icons.person_outline, 'Employee',
            '${_claim.employee}${_claim.department.isNotEmpty ? ' | ${_claim.department}' : ''}'),
        _detailRow(Icons.calendar_today_outlined, 'Expense Date', _claim.expenseDate),
        _expenseTypeRow(_claim.expenseType),
        _detailRow(Icons.payments_outlined, 'Total Amount',
            '${_claim.currency} ${_claim.totalAmount.toStringAsFixed(2)}'),
        _detailRow(Icons.receipt_outlined,  'VAT Status',  _claim.vatStatus),
        _detailRow(Icons.attach_money,      'Currency',    _claim.currency),
        _detailRow(Icons.payment_outlined,  'Payment',     _claim.paymentStatus),
        const SizedBox(height: 10),
        const Text('Description:',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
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
              _claim.description.isEmpty ? '—' : _claim.description,
              style: const TextStyle(fontSize: 13, color: _textDark)),
        ),

        if (hasAttachment) ...[
          const SizedBox(height: 14),
          const Divider(height: 1, color: _border),
          const SizedBox(height: 14),
          _buildAttachmentWidget(_claim.attachment),
        ],
      ]),
    );
  }

  Widget _buildAttachmentWidget(String fileName) {
    final color = _attachmentColor(fileName);
    final icon  = _attachmentIcon(fileName);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Icon(Icons.attach_file_outlined, size: 14, color: _textMuted),
          const SizedBox(width: 6),
          const Text('Attachment',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        ]),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withAlpha(12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha(60)),
          ),
          child: Row(children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: color.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                const SizedBox(height: 2),
                Text(
                  _fileTypeLabel(fileName),
                  style: TextStyle(fontSize: 11, color: color.withAlpha(180)),
                ),
              ],
            )),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withAlpha(60)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.visibility_outlined, size: 14, color: color),
                const SizedBox(width: 4),
                Text('View', style: TextStyle(fontSize: 11,
                    color: color, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      ],
    );
  }

  String _fileTypeLabel(String name) {
    final ext = name.toLowerCase();
    if (ext.endsWith('.pdf'))                          return 'PDF Document';
    if (ext.endsWith('.doc') || ext.endsWith('.docx')) return 'Word Document';
    if (ext.endsWith('.xls') || ext.endsWith('.xlsx')) return 'Excel Spreadsheet';
    if (_isImageFile(name))                            return 'Image File';
    return 'Attachment File';
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 15, color: _textMuted),
        const SizedBox(width: 10),
        SizedBox(width: 100,
            child: Text(label, style: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: _textDark))),
        Expanded(child: Text(value,
            style: const TextStyle(fontSize: 13, color: _textDark))),
      ]),
    );
  }

  Widget _expenseTypeRow(String type) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.category_outlined, size: 15, color: _textMuted),
        const SizedBox(width: 10),
        const SizedBox(width: 100,
            child: Text('Expense Type', style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.bold, color: _textDark))),
        Expanded(child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2CC),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(type, style: const TextStyle(
              fontSize: 12, color: Color(0xFFEA580C), fontWeight: FontWeight.bold)),
        )),
      ]),
    );
  }

  Widget _penaltyRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(6),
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
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        const Text('0 Day',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _red)),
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

  Widget _approvalStepsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(6),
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
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
        ]),
        const SizedBox(height: 6),
        Divider(color: _border),
        const SizedBox(height: 8),
        if (_loadingSteps)
          const Center(child: Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(color: _primary, strokeWidth: 2),
          ))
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
        icon = _stepCircle(_green, Icons.check_rounded);
        lineColor = _green.withAlpha(120);
        break;
      case 'rejected':
        icon = _stepCircle(_red, Icons.close_rounded);
        lineColor = _red.withAlpha(120);
        break;
      case 'pending':
        icon = _stepCircle(_primary, Icons.access_time_rounded);
        lineColor = _primary.withAlpha(100);
        break;
      default:
        icon = Container(
          width: 34, height: 34,
          decoration: BoxDecoration(color: _surface, shape: BoxShape.circle,
              border: Border.all(color: _border)),
          child: const Center(child: Text('?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textMuted))),
        );
    }

    final isPending = step.status == 'pending';

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(width: 46, child: Column(children: [
          icon,
          if (!isLast)
            Expanded(child: Container(width: 2, color: lineColor,
                margin: const EdgeInsets.symmetric(vertical: 4))),
        ])),
        Expanded(child: Container(
          margin: EdgeInsets.only(bottom: isLast ? 0 : 14),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isPending ? _primary.withAlpha(8) : _surface,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left:   BorderSide(color: isPending ? _primary : Colors.transparent, width: 3),
              top:    const BorderSide(color: _border),
              right:  const BorderSide(color: _border),
              bottom: const BorderSide(color: _border),
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(
                step.status == 'approved' ? Icons.check_circle_outline
                    : step.status == 'rejected' ? Icons.cancel_outlined
                    : Icons.description_outlined,
                size: 13,
                color: isPending ? _primary : _textMuted,
              ),
              const SizedBox(width: 4),
              Text('${_stepLabel(step.status)}:  ',
                  style: TextStyle(fontSize: 12,
                      color: isPending ? _primary : _textMuted,
                      fontWeight: FontWeight.w600)),
              Text(step.role,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold,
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
                    style: TextStyle(fontSize: 11,
                        color: isPending ? _primary : _textDark,
                        fontWeight: FontWeight.w500)),
              ),
            if (step.date.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Date: ${step.date}',
                  style: const TextStyle(fontSize: 11, color: _textMuted)),
            ],
          ]),
        )),
      ]),
    );
  }

  Widget _stepCircle(Color color, IconData icon) => Container(
    width: 34, height: 34,
    decoration: BoxDecoration(
        color: color.withAlpha(30), shape: BoxShape.circle,
        border: Border.all(color: color.withAlpha(100))),
    child: Icon(icon, color: color, size: 18),
  );

  String _stepLabel(String status) {
    switch (status) {
      case 'approved': return 'Approved';
      case 'rejected': return 'Rejected';
      default:         return 'Pending';
    }
  }

  Widget _decisionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(6),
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
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
        ]),
        const SizedBox(height: 14),
        const Text('Select an action',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textDark)),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _actionButton('Approved', Icons.check, _green)),
          const SizedBox(width: 10),
          Expanded(child: _actionButton('Rejected', Icons.close, _red)),
        ]),
        const SizedBox(height: 14),
        const Text('Remarks',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textDark)),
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
                ? const SizedBox(width: 18, height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send_rounded, size: 18, color: Colors.white),
            label: Text(_isSubmitting ? 'Submitting...' : 'Submit',
                style: const TextStyle(color: Colors.white, fontSize: 14,
                    fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _selectedAction == 'Rejected' ? _red : _primary,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
          border: Border.all(color: isSelected ? color : _border,
              width: isSelected ? 1.5 : 1),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 16, color: isSelected ? color : _textMuted),
          const SizedBox(width: 6),
          Text(action == 'Approved' ? 'Approve' : 'Reject',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold,
                  color: isSelected ? color : _textMuted)),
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

// ── Approval Step model ────────────────────────────────────────────────────────
class _ApprovalStep {
  final String       role, label, date, status;
  final List<String> approvers;

  _ApprovalStep({
    required this.role, required this.label,
    required this.approvers, required this.date, required this.status,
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
    if      (rawStatus.contains('approv'))         status = 'approved';
    else if (rawStatus.contains('reject'))         status = 'rejected';
    else if (rawStatus.contains('pending') ||
        rawStatus.contains('current'))        status = 'pending';
    else                                           status = 'waiting';

    return _ApprovalStep(
      role:      get(['role', 'stepName', 'title']),
      label:     get(['label', 'action']),
      approvers: approvers,
      date:      get(['date', 'actionDate']),
      status:    status,
    );
  }
}