import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../../../../body/views/body_screen.dart';
import '../../../../home/views/home_screen.dart';
import '../../onsite_edit/views/onsite_edit_screen.dart';
import '../../views/onside_report_screen.dart';

class OnsiteReviewPage extends StatefulWidget {
  final OnsideSupportRecord record;
  const OnsiteReviewPage({super.key, required this.record});

  @override
  State<OnsiteReviewPage> createState() => _OnsiteReviewPageState();
}

class _OnsiteReviewPageState extends State<OnsiteReviewPage>
    with SingleTickerProviderStateMixin {
  static const Color _primary   = Color(0xFF29ABE2);
  static const Color _surface   = Color(0xFFF8FAFD);
  static const Color _border    = Color(0xFFE4EAF2);
  static const Color _textDark  = Color(0xFF1E2A3B);
  static const Color _textMuted = Color(0xFF8C97A8);
  static const Color _green     = Color(0xFF22C55E);
  static const Color _red       = Color(0xFFEF4444);
  static const Color _amber     = Color(0xFFF59E0B);
  static const Color _purple    = Color(0xFF8B5CF6);
  static const Color _finished  = Color(0xFF8B5CF6);

  late OnsideSupportRecord _record;
  late int _calYear;
  late int _calMonth;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  final Map<String, bool> _fileExistsCache = {};

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _initCalendar();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 380));
    _fadeAnim =
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim =
        Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
            .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();

    debugPrint('=== ATTACHMENT DEBUG ===');
    debugPrint('Attachment: ${_record.attachment}');
    debugPrint('Record ID: ${_record.id}');
    debugPrint('========================');
  }

  void _initCalendar() {
    final now = DateTime.now();
    _calYear  = now.year;
    _calMonth = now.month;
    if (_record.startDate.isNotEmpty && _record.startDate != '-') {
      try {
        const months = {
          'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5,  'Jun': 6,
          'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10,'Nov': 11, 'Dec': 12
        };
        final parts = _record.startDate.split('-');
        if (parts.length == 3) {
          _calYear  = int.parse(parts[2]);
          _calMonth = months[parts[1]] ?? now.month;
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'Approved': return _green;
      case 'Rejected': return _red;
      case 'Finished': return _finished;
      default:         return _amber;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'Approved': return Icons.check_circle_rounded;
      case 'Rejected': return Icons.cancel_rounded;
      case 'Finished': return Icons.verified_rounded;
      default:         return Icons.schedule_rounded;
    }
  }

  String _monthName(int m) => const [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ][m];

  String _formatTimeRange(String start, String end) {
    if (start.isEmpty && end.isEmpty) return 'Not specified';
    String fmt(String t) {
      if (t.length >= 5) {
        final hour    = int.tryParse(t.substring(0, 2)) ?? 0;
        final minute  = t.substring(3, 5);
        final period  = hour >= 12 ? 'PM' : 'AM';
        final display = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
        return '$display:$minute $period';
      }
      return t;
    }
    return '${fmt(start)} → ${fmt(end)}';
  }

  Future<void> _openEditPage() async {
    final result = await Navigator.push<OnsideSupportRecord>(
      context,
      MaterialPageRoute(builder: (_) => EditOnsideRequestPage(record: _record)),
    );
    if (result != null && mounted) {
      setState(() => _record = result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data refreshed successfully'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  bool _isImageAttachment(String fileName) {
    final ext = fileName.toLowerCase();
    return ext.endsWith('.jpg')  || ext.endsWith('.jpeg') ||
        ext.endsWith('.png')  || ext.endsWith('.gif')  ||
        ext.endsWith('.bmp')  || ext.endsWith('.webp');
  }

  Future<bool> _checkFileExists(String fileName) async {
    if (_fileExistsCache.containsKey(fileName)) {
      return _fileExistsCache[fileName]!;
    }
    const baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';
    final urlsToTry = [
      '$baseUrl/uploads/$fileName',
      '$baseUrl/attachments/$fileName',
      '$baseUrl/files/$fileName',
      '$baseUrl/images/$fileName',
      '$baseUrl/$fileName',
    ];
    for (final url in urlsToTry) {
      try {
        final response = await http.head(Uri.parse(url));
        if (response.statusCode == 200) {
          _fileExistsCache[fileName] = true;
          return true;
        }
      } catch (e) {}
    }
    _fileExistsCache[fileName] = false;
    return false;
  }

  void _showFileMissingDialog(String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          const Text('File Not Found'),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('The attachment file could not be found on the server.',
                style: TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('File details:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 4),
                Text(fileName,
                    style: const TextStyle(fontSize: 12, fontFamily: 'monospace')),
              ]),
            ),
            const SizedBox(height: 16),
            const Text(
              'Possible reasons:\n'
                  '• The file was not uploaded successfully\n'
                  '• The file was deleted from the server\n'
                  '• The file path is incorrect\n\n'
                  'Please contact support to resolve this issue.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ── Calendar ──────────────────────────────────────────────────────────────
  Widget _buildCalendar() {
    final daysInMonth  = DateUtils.getDaysInMonth(_calYear, _calMonth);
    final firstWeekday = DateTime(_calYear, _calMonth, 1).weekday % 7;
    final today        = DateTime.now();
    const headers      = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    final Set<int> highlightDays = {};
    const months = {
      'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5,  'Jun': 6,
      'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10,'Nov': 11, 'Dec': 12
    };

    if (_record.supportDates.isNotEmpty) {
      for (final d in _record.supportDates) {
        try {
          if (d.contains('T')) {
            final dt = DateTime.parse(d);
            if (dt.year == _calYear && dt.month == _calMonth) {
              highlightDays.add(dt.day);
            }
          } else {
            final parts = d.split('-');
            if (parts.length == 3) {
              final y  = int.parse(parts[2]);
              final mo = months[parts[1]] ?? 0;
              final dy = int.parse(parts[0]);
              if (y == _calYear && mo == _calMonth) highlightDays.add(dy);
            }
          }
        } catch (_) {}
      }
    }

    if (highlightDays.isEmpty &&
        _record.startDate.isNotEmpty &&
        _record.startDate != '-') {
      try {
        final parts = _record.startDate.split('-');
        if (parts.length == 3) {
          final y  = int.parse(parts[2]);
          final mo = months[parts[1]] ?? 0;
          final dy = int.parse(parts[0]);
          if (y == _calYear && mo == _calMonth) highlightDays.add(dy);
        }
      } catch (_) {}
    }

    return Column(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _calNavBtn(Icons.chevron_left_rounded, () => setState(() {
            if (_calMonth == 1) { _calYear--; _calMonth = 12; }
            else { _calMonth--; }
          })),
          Text('${_monthName(_calMonth)} $_calYear',
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
          _calNavBtn(Icons.chevron_right_rounded, () => setState(() {
            if (_calMonth == 12) { _calYear++; _calMonth = 1; }
            else { _calMonth++; }
          })),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: headers
            .map((h) => Expanded(
          child: Center(
            child: Text(h,
                style: const TextStyle(
                    fontSize: 11,
                    color: _textMuted,
                    fontWeight: FontWeight.w600)),
          ),
        ))
            .toList(),
      ),
      const SizedBox(height: 6),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 4,
          crossAxisSpacing: 2,
          childAspectRatio: 1.2,
        ),
        itemCount: firstWeekday + daysInMonth,
        itemBuilder: (_, i) {
          if (i < firstWeekday) return const SizedBox();
          final day           = i - firstWeekday + 1;
          final isHighlighted = highlightDays.contains(day);
          final isToday       = day == today.day &&
              _calMonth == today.month &&
              _calYear  == today.year;
          return Center(
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isHighlighted
                    ? _primary
                    : isToday
                    ? _primary.withAlpha(28)
                    : Colors.transparent,
                border: isToday && !isHighlighted
                    ? Border.all(color: _primary, width: 1.5)
                    : null,
              ),
              child: Center(
                child: Text('$day',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: (isHighlighted || isToday)
                          ? FontWeight.bold
                          : FontWeight.w400,
                      color: isHighlighted
                          ? Colors.white
                          : isToday
                          ? _primary
                          : _textDark,
                    )),
              ),
            ),
          );
        },
      ),
    ]);
  }

  Widget _calNavBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32, height: 32,
      decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _border)),
      child: Icon(icon, size: 18, color: _textMuted),
    ),
  );

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final statusClr    = _statusColor(_record.status);
    final isPending    = _record.status == 'Pending';
    final formattedTime = _formatTimeRange(_record.startTime, _record.endTime);

    return BodyPage(
      title: const Center(
        child: Text(
          'REVIEW ONSITE SUPPORT',
          style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context, _record),
      ),
      actions: [
        if (isPending)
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
            // Fills full remaining height — stays fixed so blue header
            // never shows through when cards scroll upward
            color: const Color(0xFFF5F7FB),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderCard(statusClr, isPending),
                      const SizedBox(height: 14),
                      _buildCompanyCard(),
                      const SizedBox(height: 14),
                      _buildSupportCard(),
                      const SizedBox(height: 14),
                      _buildCalendarCard(formattedTime, statusClr),
                      const SizedBox(height: 20),
                      _buildCloseBtn(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Cards ─────────────────────────────────────────────────────────────────
  Widget _buildHeaderCard(Color statusClr, bool isPending) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(8),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('# Onsite ID: ${_record.id}',
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: _textDark)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusClr.withAlpha(26),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusClr.withAlpha(76)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(_statusIcon(_record.status), size: 14, color: statusClr),
              const SizedBox(width: 4),
              Text(_record.status,
                  style: TextStyle(
                      fontSize: 12,
                      color: statusClr,
                      fontWeight: FontWeight.bold)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        _infoRow(Icons.person_outline, 'Employee',
            '${_record.requester} | ${_record.position}'),
        const SizedBox(height: 4),
        _infoRow(Icons.apartment_outlined, 'Department', _record.department),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.calendar_today_outlined, size: 16, color: _textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Created: ${_record.createdDate}',
                style: const TextStyle(fontSize: 13, color: _textDark)),
          ),
          if (isPending)
            GestureDetector(
              onTap: _openEditPage,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _primary.withAlpha(50)),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.edit_outlined, size: 12, color: _primary),
                  SizedBox(width: 4),
                  Text('Modify',
                      style: TextStyle(
                          fontSize: 11,
                          color: _primary,
                          fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
        ]),
      ]),
    );
  }

  Widget _buildCompanyCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(8),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Company & Location',
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 12),
        _iconInfoRow(Icons.business_center, _primary, 'Company',
            _record.companyName),
        const SizedBox(height: 12),
        _iconInfoRow(
            Icons.location_on,
            _primary,
            'Location',
            _record.comLocation.isNotEmpty
                ? _record.comLocation
                : 'On-Site'),
      ]),
    );
  }

  Widget _buildSupportCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(8),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Support Details',
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 12),
        _iconInfoRow(Icons.build, _purple, 'Support Type', _record.supportType),
        const SizedBox(height: 12),
        _iconInfoRow(Icons.date_range, _amber, 'Period', _record.periodRequest),
        const SizedBox(height: 14),
        const Divider(height: 1, color: _border),
        const SizedBox(height: 14),
        _iconInfoRow(Icons.description, _green, 'Purpose',
            _record.purpose.isEmpty ? '-' : _record.purpose),
        if (_record.attachment.isNotEmpty && _record.attachment != '-') ...[
          const SizedBox(height: 12),
          const Divider(height: 1, color: _border),
          const SizedBox(height: 12),
          _buildAttachmentWidget(),
        ],
      ]),
    );
  }

  Widget _buildAttachmentWidget() {
    final fileName = _record.attachment;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: Colors.red.withAlpha(26),
              borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.error_outline, size: 18, color: Colors.red),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Attachment',
                style: TextStyle(fontSize: 12, color: _textMuted)),
            const SizedBox(height: 2),
            Text(fileName,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.red),
                overflow: TextOverflow.ellipsis,
                maxLines: 2),
          ]),
        ),
        GestureDetector(
          onTap: () => _showFileMissingDialog(fileName),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: Colors.red.withAlpha(26),
                borderRadius: BorderRadius.circular(8)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.error, size: 14, color: Colors.red),
              SizedBox(width: 4),
              Text('Missing',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.red,
                      fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.red.withAlpha(10),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red.withAlpha(50))),
        child: const Row(children: [
          Icon(Icons.info_outline, size: 16, color: Colors.red),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'The attachment file could not be found on the server. Please contact support.',
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _buildCalendarCard(String formattedTime, Color statusClr) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(8),
              blurRadius: 8, offset: const Offset(0, 2))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: statusClr.withAlpha(26),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.calendar_month_rounded, size: 16, color: statusClr),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Period: ${_record.periodRequest}',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: _textDark)),
          ),
        ]),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            _record.startDate == _record.endDate
                ? _record.startDate
                : '${_record.startDate} → ${_record.endDate}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
          ),
        ),
        const SizedBox(height: 14),
        _buildCalendar(),
        const SizedBox(height: 14),
        const Divider(height: 1, color: _border),
        const SizedBox(height: 14),
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: _amber.withAlpha(26),
                borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.access_time, size: 16, color: _amber),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Time: $formattedTime',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _textDark)),
          ),
        ]),
      ]),
    );
  }

  Widget _buildCloseBtn() {
    return SizedBox(
      width: double.infinity, height: 48,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context, _record),
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          elevation: 0,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Close',
            style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  // ── Helper rows ───────────────────────────────────────────────────────────
  Widget _infoRow(IconData icon, String label, String value) {
    return Row(children: [
      Icon(icon, size: 16, color: _textMuted),
      const SizedBox(width: 8),
      Expanded(
        child: Text('$label: $value',
            style: const TextStyle(fontSize: 13, color: _textDark)),
      ),
    ]);
  }

  Widget _iconInfoRow(IconData icon, Color color, String label, String value) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: _textMuted)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _textDark),
              overflow: TextOverflow.ellipsis,
              maxLines: 2),
        ]),
      ),
    ]);
  }
}