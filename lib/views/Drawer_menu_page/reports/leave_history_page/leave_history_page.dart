import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/reports/leave_history_page/leave_review_page/leave_review_page.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart';

class LeaveHistoryPage extends StatefulWidget {
  const LeaveHistoryPage({super.key});

  @override
  State<LeaveHistoryPage> createState() => _LeaveHistoryPageState();
}

class _LeaveHistoryPageState extends State<LeaveHistoryPage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedCards = {};

  // Pagination State
  int _currentPage = 1;
  final int _itemsPerPage = 3;

  // Professional Color Palette
  static const Color primaryBlue = Color(0xFF0EA5E9);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);

  final List<Map<String, dynamic>> _leaveData = [
    {
      'id': '665',
      'name': 'Porlinh',
      'role': 'Developer',
      'status': 'Approved',
      'requestDate': '31-Mar-2026',
      'leavePeriod': '1.5 Days',
      'leaveRange': '17-Apr-26 – 18-Apr-26',
      'approvedDate': '02-Apr-2026',
      'leaveType': 'Annual Leave',
      'reason': 'Visit Home',
      'remarks': '"Dear Boss/Head/Senior, Please allow me to take a few days off. Thank you for your kindness."',
      'penalty': '0',
    },
    {
      'id': '666',
      'name': 'Sokha Ly',
      'role': 'Designer',
      'status': 'Approved',
      'requestDate': '01-Apr-2026',
      'leavePeriod': '3 Days',
      'leaveRange': '05-Apr-26 – 07-Apr-26',
      'approvedDate': '03-Apr-2026',
      'leaveType': 'Sick Leave',
      'reason': 'Medical Treatment',
      'remarks': '"I need to attend a medical appointment and require a few days to recover."',
      'penalty': '0',
    },
    {
      'id': '667',
      'name': 'Dara Keo',
      'role': 'Backend Dev',
      'status': 'Pending',
      'requestDate': '05-Apr-2026',
      'leavePeriod': '2 Days',
      'leaveRange': '10-Apr-26 – 11-Apr-26',
      'approvedDate': '-',
      'leaveType': 'Annual Leave',
      'reason': 'Family Event',
      'remarks': '"Attending my sister\'s wedding ceremony. Kindly approve my leave request."',
      'penalty': '0',
    },
    {
      'id': '668',
      'name': 'Malis Chan',
      'role': 'HR Manager',
      'status': 'Rejected',
      'requestDate': '07-Apr-2026',
      'leavePeriod': '1 Day',
      'leaveRange': '12-Apr-26',
      'approvedDate': '08-Apr-2026',
      'leaveType': 'Emergency Leave',
      'reason': 'Personal Matter',
      'remarks': '"I have an urgent personal matter to attend to and need one day off."',
      'penalty': '1',
    },
  ];

  List<Map<String, dynamic>> get _allFiltered {
    final q = _searchController.text.toLowerCase();
    if (q.isEmpty) return _leaveData;
    return _leaveData
        .where((e) =>
    (e['name'] as String).toLowerCase().contains(q) ||
        (e['leaveType'] as String).toLowerCase().contains(q) ||
        (e['status'] as String).toLowerCase().contains(q) ||
        (e['reason'] as String).toLowerCase().contains(q))
        .toList();
  }

  List<Map<String, dynamic>> get _pagedFiltered {
    final filtered = _allFiltered;
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    if (startIndex >= filtered.length) return [];
    return filtered.skip(startIndex).take(_itemsPerPage).toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Approved': return const Color(0xFF10B981);
      case 'Pending': return const Color(0xFFF59E0B);
      case 'Rejected': return const Color(0xFFEF4444);
      default: return Colors.grey;
    }
  }

  void _updateStatus(int indexInPaged, String newStatus) {
    setState(() {
      final pagedItems = _pagedFiltered;
      final itemToUpdate = pagedItems[indexInPaged];
      final originalIndex = _leaveData.indexOf(itemToUpdate);

      _leaveData[originalIndex]['status'] = newStatus;
      if (newStatus == 'Approved') {
        _leaveData[originalIndex]['approvedDate'] = '04-May-2026';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pagedItems = _pagedFiltered;
    final totalFilteredCount = _allFiltered.length;
    final totalPages = (totalFilteredCount / _itemsPerPage).ceil();

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE HISTORY',
          style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
        onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage())),
        ),
        const SizedBox(width: 8),
      ],
      child: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: pagedItems.isEmpty
                ? const Center(child: Text("No records found", style: TextStyle(color: Colors.grey)))
                : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: pagedItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final item = pagedItems[index];
                final isExpanded = _expandedCards.contains(index);
                return _buildLeaveCard(item, index, isExpanded);
              },
            ),
          ),

          if (totalPages > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: PaginationWidget(
                currentPage: _currentPage,
                totalPages: totalPages,
                onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                onNext: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                onPageTap: (page) => setState(() => _currentPage = page),
              ),
            ),
        ],
      ),
    );
  }

  // 1. Add state variables at the top of your _LeaveHistoryPageState
  String _selectedEmployee = 'Bo Polin';
  String _selectedDept = 'Department';
  String _selectedLeaveType = 'Leave Type';
  String _selectedYear = '2026';
  String _selectedMonth = 'Month';

  // 2. Updated Filter Section
  Widget _buildFilterSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderLight.withOpacity(0.8)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Dropdown Row with Selection Logic
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      _buildSelectableDropdown(_selectedEmployee, ['Bo Polin', 'Sokha Ly', 'Dara Keo'], (val) {
                        setState(() => _selectedEmployee = val);
                      }),
                      _buildSelectableDropdown(_selectedDept, ['IT', 'HR', 'Design', 'Department'], (val) {
                        setState(() => _selectedDept = val);
                      }),
                      _buildSelectableDropdown(_selectedLeaveType, ['Annual Leave', 'Sick Leave', 'Leave Type'], (val) {
                        setState(() => _selectedLeaveType = val);
                      }),
                      _buildSelectableDropdown(_selectedYear, ['2024', '2025', '2026'], (val) {
                        setState(() => _selectedYear = val);
                      }),
                      _buildSelectableDropdown(_selectedMonth, ['Jan', 'Feb', 'Mar', 'Month'], (val) {
                        setState(() => _selectedMonth = val);
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Search Field
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() => _currentPage = 1),
            decoration: InputDecoration(
              hintText: 'Search records...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: primaryBlue, size: 20),
              filled: true,
              fillColor: surfaceColor,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: borderLight),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Functional Selectable Dropdown
  Widget _buildSelectableDropdown(String currentLabel, List<String> options, Function(String) onSelected) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      itemBuilder: (BuildContext context) {
        return options.map((String choice) {
          return PopupMenuItem<String>(
            value: choice,
            child: Text(choice, style: const TextStyle(fontSize: 13)),
          );
        }).toList();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currentLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.black54),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaveCard(Map<String, dynamic> item, int index, bool isExpanded) {
    final status = item['status'] as String;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: primaryBlue.withOpacity(0.1),
                  child: Text(item['name'][0], style: const TextStyle(color: primaryBlue, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['name'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      Text(item['role'], style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                _statusBadge(status),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5, indent: 16, endIndent: 16),
          _buildTableArea(item),
          _buildDetailRow(Icons.calendar_today_outlined, const Color(0xFF6366F1), 'Type', item['leaveType']),
          _buildDetailRow(Icons.help_outline_rounded, const Color(0xFFF97316), 'Reason', item['reason']),
          _buildDetailRow(Icons.check_circle_outline, const Color(0xFF10B981), 'Approved Date', item['approvedDate']),

          InkWell(
            onTap: () => setState(() => isExpanded ? _expandedCards.remove(index) : _expandedCards.add(index)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: surfaceColor, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20))),
              child: Row(
                children: [
                  const Text('More Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.blueGrey)),
                  const Spacer(),
                  Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.blueGrey, size: 18),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            _buildDetailRow(Icons.chat_bubble_outline, const Color(0xFF8B5CF6), 'Remarks', item['remarks'], multiLine: true),
            _buildDetailRow(Icons.warning_amber_rounded, const Color(0xFFEF4444), 'Penalty', item['penalty']),
            if (status == 'Pending') _buildAdminActions(index),
            _buildInfoAction(context),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildAdminActions(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _updateStatus(index, 'Approved'),
              icon: const Icon(Icons.check, size: 16, color: Colors.white),
              label: const Text('APPROVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _updateStatus(index, 'Rejected'),
              icon: const Icon(Icons.close, size: 16, color: Colors.white),
              label: const Text('REJECT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: _statusColor(status).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(color: _statusColor(status), fontSize: 10, fontWeight: FontWeight.w900)),
    );
  }

  Widget _buildTableArea(Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildMeta('ID', item['id']),
            _buildMeta('REQUESTED', item['requestDate']),
            _buildMeta('PERIOD', item['leavePeriod'], isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _buildMeta(String label, String value, {bool isBold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 11, fontWeight: isBold ? FontWeight.w800 : FontWeight.w600)),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, Color iconColor, String label, String value, {bool multiLine = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: multiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 8),
          SizedBox(width: 95, child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.blueGrey))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569)))),
        ],
      ),
    );
  }

  Widget _buildInfoAction(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaveReviewPage())),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: primaryBlue, size: 16),
              SizedBox(width: 8),
              Text('REVIEW FULL HISTORY', style: TextStyle(color: primaryBlue, fontSize: 11, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }
}