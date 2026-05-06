import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart';

class LeaveDecisionPage extends StatefulWidget {
  const LeaveDecisionPage({super.key});

  @override
  State<LeaveDecisionPage> createState() => _LeaveDecisionPageState();
}

class _LeaveDecisionPageState extends State<LeaveDecisionPage> {
  // Professional Color Palette
  static const Color primaryBlue = Color(0xFF0EA5E9);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);

  // State Variables
  String selectedUser = 'Bo Polin';
  String selectedStatus = 'Pending';
  String selectedDept = 'IT Dept';
  String selectedYear = '2026';
  String selectedMonth = 'May';

  int _currentPage = 1;
  static const int _itemsPerPage = 5;

  // Mock Data - Status is now mutable
  final List<LeaveDecisionRecord> allLeaveDecisions = [
    LeaveDecisionRecord(
      id: 'LV-2026-001',
      requester: 'Sophea Keo',
      department: 'Engineering',
      requestDate: '28 Apr 2026',
      leavePeriod: '15 – 17 Apr 2026',
      leaveType: 'Annual Leave',
      reason: 'Family trip to Siem Reap',
      remarks: 'N/A',
      status: 'Pending',
      approver: 'Dara Mao',
    ),
    LeaveDecisionRecord(
      id: 'LV-2026-002',
      requester: 'Vannak Pen',
      department: 'IT Support',
      requestDate: '25 Apr 2026',
      leavePeriod: '20 Apr 2026',
      leaveType: 'Sick Leave',
      reason: 'Medical checkup',
      remarks: 'Doctor note attached',
      status: 'Approved',
      approver: 'Dara Mao',
    ),
  ];

  // ── DECISION LOGIC ────────────────────────────────────────────────────────
  void _handleDecision(LeaveDecisionRecord record, String newStatus) {
    // Safety check: Don't process if already decided
    if (record.status != 'Pending') return;

    setState(() {
      record.status = newStatus;
    });

    Navigator.pop(context); // Close Detail Sheet

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Request ${record.id} has been $newStatus'),
        backgroundColor: newStatus == 'Approved' ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (allLeaveDecisions.length / _itemsPerPage).ceil().clamp(1, 999);
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final paginatedRecords = allLeaveDecisions.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE DECISIONS',
          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.8),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
                (r) => false,
          ),
        ),
      ],
      child: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSummaryGrid(),
                const SizedBox(height: 24),
                _buildFilterGrid(),
                const SizedBox(height: 28),
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Text(
                    'RECENT REQUESTS',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 1),
                  ),
                ),
                const SizedBox(height: 12),
                ...paginatedRecords.map((record) => _buildLeaveCard(record)).toList(),
                const SizedBox(height: 30),
              ],
            ),
          ),
          if (allLeaveDecisions.isNotEmpty)
            PaginationWidget(
              currentPage: _currentPage,
              totalPages: totalPages,
              onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
              onNext: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
              onPageTap: (page) => setState(() => _currentPage = page),
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey, size: 20),
          hintText: 'Search request...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Pending', '124', Icons.timer_outlined, Colors.orange)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('Approved', '693', Icons.check_circle_outline, Colors.green)),
      ],
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(count, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
          Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildFilterGrid() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderLight),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded, size: 18, color: primaryBlue),
              SizedBox(width: 8),
              Text('Selection Filters', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildDropdown('REQUESTER', selectedUser, ['Bo Polin', 'All'], (v) => setState(() { selectedUser = v!; _currentPage = 1; }))),
              const SizedBox(width: 12),
              Expanded(child: _buildDropdown('DEPARTMENT', selectedDept, ['IT Dept', 'HR', 'Admin'], (v) => setState(() { selectedDept = v!; _currentPage = 1; }))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildDropdown('STATUS', selectedStatus, ['Pending', 'Approved', 'Rejected'], (v) => setState(() { selectedStatus = v!; _currentPage = 1; }))),
              const SizedBox(width: 12),
              Expanded(child: _buildDropdown('YEAR', selectedYear, ['2025', '2026', '2027'], (v) => setState(() { selectedYear = v!; _currentPage = 1; }))),
            ],
          ),
          const SizedBox(height: 16),
          _buildDropdown('MONTH', selectedMonth, ['January', 'February', 'May', 'June'], (v) => setState(() { selectedMonth = v!; _currentPage = 1; })),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5)),
        ),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderLight),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.expand_more_rounded, size: 18, color: Colors.blueGrey),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
              onChanged: onChanged,
              items: items.map((String val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaveCard(LeaveDecisionRecord record) {
    Color statusColor;
    switch (record.status) {
      case 'Approved':
        statusColor = Colors.green;
        break;
      case 'Rejected':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.orange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showDetailSheet(record),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: primaryBlue.withOpacity(0.1),
                    child: Text(record.requester[0], style: const TextStyle(color: primaryBlue, fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(record.requester, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        Text(record.id, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                      ],
                    ),
                  ),
                  _buildStatusBadge(record.status, statusColor),
                ],
              ),
              const Divider(height: 24, thickness: 0.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoTile('LEAVE TYPE', record.leaveType),
                  _infoTile('PERIOD', record.leavePeriod),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetailSheet(LeaveDecisionRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.82,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10))),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('REQUEST INFO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: primaryBlue, letterSpacing: 1)),
                  _buildStatusBadge(record.status, record.status == 'Approved' ? Colors.green : (record.status == 'Rejected' ? Colors.red : Colors.orange)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(record.id, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
                  const SizedBox(height: 20),
                  _buildDetailGrid(record),
                  const SizedBox(height: 20),
                  _buildNoteBox('REASON', record.reason),
                  const SizedBox(height: 12),
                  _buildNoteBox('REMARKS', record.remarks),
                  const SizedBox(height: 30),
                ],
              ),
            ),

            // ACTION SECTION: Inside _showDetailSheet
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
              decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFF1F5F9)))
              ),
              child: record.status == 'Pending'
                  ? Row(
                children: [
                  Expanded(
                      child: _actionButton(
                          'Approve',
                          Colors.green,
                              () => _handleDecision(record, 'Approved')
                      )
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _actionButton(
                          'Reject',
                          Colors.red,
                              () => _handleDecision(record, 'Rejected')
                      )
                  ),
                ],
              )
                  : SizedBox(
                width: double.infinity,
                child: _actionButton(
                    'Close Detail',
                    Colors.blueGrey,
                        () => Navigator.pop(context)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailGrid(LeaveDecisionRecord record) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderLight)),
      child: Column(
        children: [
          _gridRow('REQUESTER', record.requester, 'DEPT', record.department),
          const Divider(height: 24),
          _gridRow('LEAVE TYPE', record.leaveType, 'APPROVER', record.approver),
          const Divider(height: 24),
          _gridRow('REQUEST DATE', record.requestDate, 'PERIOD', record.leavePeriod),
        ],
      ),
    );
  }

  Widget _gridRow(String l1, String v1, String l2, String v2) {
    return Row(
      children: [
        Expanded(child: _minimalTile(l1, v1)),
        if (l2.isNotEmpty) Expanded(child: _minimalTile(l2, v2)),
      ],
    );
  }

  Widget _minimalTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.blueGrey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
      ],
    );
  }

  Widget _buildNoteBox(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderLight)),
          child: Text(value, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4)),
        ),
      ],
    );
  }

  Widget _actionButton(String label, Color color, VoidCallback onTap) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade400, fontSize: 9, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
      ],
    );
  }
}

class LeaveDecisionRecord {
  final String id, requester, department, requestDate, leavePeriod, leaveType, reason, remarks, approver;
  String status; // Made non-final to allow state updates

  LeaveDecisionRecord({
    required this.id,
    required this.requester,
    required this.department,
    required this.requestDate,
    required this.leavePeriod,
    required this.leaveType,
    required this.reason,
    required this.remarks,
    required this.status,
    required this.approver,
  });
}