import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';
import '../../leave_request/leave_review/views/leave_review.dart';




class LeaveDecisionPage extends StatefulWidget {
  const LeaveDecisionPage({super.key});

  @override
  State<LeaveDecisionPage> createState() => _LeaveDecisionPageState();
}

class _LeaveDecisionPageState extends State<LeaveDecisionPage> {
  static const Color primaryBlue = Color(0xFF0EA5E9);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  String selectedUser = 'All';
  String selectedStatus = 'All';
  String selectedDept = 'All';
  String selectedYear = '2026';
  String selectedMonth = 'May';
  String searchQuery = '';

  int _currentPage = 1;
  static const int _itemsPerPage = 5;

  List<String> _employeeOptions = ['All'];
  List<String> _departmentOptions = ['All'];
  Map<String, String> _empDeptMap = {};
  bool _loadingFilters = true;
  String? _filterError;

  List<LeaveDecisionRecord> allLeaveDecisions = [];

  @override
  void initState() {
    super.initState();
    _fetchFilters();
    _fetchLeaveRequests();
  }

  Map<String, dynamic> _recordToMap(LeaveDecisionRecord r) {
    // ── Calculate days taken ───────────────────────────────────────────────
    String leavePeriod = '1 Day(s)';
    String leaveRange  = r.leavePeriod; // e.g. "05 May 2026" or "15 Apr – 17 Apr 2026"

    if (r.leavePeriod.contains(' – ')) {
      final parts = r.leavePeriod.split(' – ');
      if (parts.length == 2) {
        final start = _parseDateString(parts[0]);
        final end   = _parseDateString(parts[1]);
        if (start != null && end != null) {
          leavePeriod = '${end.difference(start).inDays + 1} Day(s)';
        }
      }
    }
    // Single-day: leaveRange same as leavePeriod, period = "1 Day(s)"

    return {
      // ── LeaveReviewPage getters ──────────────────────────────────────────
      'id':           r.id,              // _id       → status bar + API call
      'name':         r.requester,       // _name     → "Employee" row + fallback step
      'role':         r.department,      // _role     → "Employee" row suffix + fallback step
      'requestDate':  r.requestDate,     // _requestDate → "Request Date" row + fallback step date
      'leaveType':    r.leaveType,       // _leaveType   → orange chip
      'leavePeriod':  leavePeriod,       // _leavePeriod → "Days Taken" row  e.g. "3 Day(s)"
      'leaveRange':   leaveRange,        // _leaveRange  → "Leave Dates" row e.g. "15 Apr – 17 Apr 2026"
      'reason':       r.reason,          // _reason      → "Reason" row
      'remarks':      r.remarks,         // _remarks     → blue-left-border remarks box
      'status':       r.status,          // _status      → status badge + fallback steps logic
      'penalty':      '0',               // _penalty     → "Penalty: 0 Day"
      'approvedDate': r.status == 'Approved'
          ? r.requestDate
          : '—',                         // _approvedDate → "Approved Date" row (Approved only)
    };
  }

  String _calculateLeaveDays(LeaveDecisionRecord r) {
    try {
      if (r.leavePeriod.contains(' – ')) {
        final parts = r.leavePeriod.split(' – ');
        if (parts.length == 2) {
          final start = _parseDateString(parts[0]);
          final end = _parseDateString(parts[1]);
          if (start != null && end != null) {
            final days = end.difference(start).inDays + 1;
            return '$days Day(s)';
          }
        }
      }
      return '1 Day(s)';
    } catch (e) {
      return '1 Day(s)';
    }
  }

  String _parseDateToISO(String dateStr) {
    try {
      final date = _parseDateString(dateStr);
      if (date != null) {
        return date.toIso8601String();
      }
    } catch (e) {
      debugPrint('Date parse error: $e');
    }
    return DateTime.now().toIso8601String();
  }

  DateTime? _parseDateString(String dateStr) {
    try {
      final parts = dateStr.trim().split(' ');
      if (parts.length >= 3) {
        final day = int.parse(parts[0]);
        final month = _getMonthNumber(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      debugPrint('Date parse error: $e');
    }
    return null;
  }

  int _getMonthNumber(String monthAbbr) {
    const months = {
      'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
      'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12
    };
    return months[monthAbbr] ?? 1;
  }

  String _getMonthAbbr(String monthName) {
    const monthMap = {
      'January': 'Jan', 'February': 'Feb', 'March': 'Mar', 'April': 'Apr',
      'May': 'May', 'June': 'Jun', 'July': 'Jul', 'August': 'Aug',
      'September': 'Sep', 'October': 'Oct', 'November': 'Nov', 'December': 'Dec',
      'All': 'All'
    };
    return monthMap[monthName] ?? monthName.substring(0, 3);
  }

  Future<void> _fetchFilters() async {
    setState(() { _loadingFilters = true; _filterError = null; });
    try {
      final token = await AuthService.getToken();
      final headers = {
        'Authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      };

      final response = await http.get(
        Uri.parse('$_baseUrl/api/Master/User/GetAllEmployees?username=eadmin'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('GetAllEmployees response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> raw = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['Data'] ??
            decoded['employees'] ?? decoded['Employees'] ??
            decoded['result'] ?? decoded['Result'] ?? []);

        final Set<String> employeeSet = {};
        final Set<String> departmentSet = {};
        final Map<String, String> empDeptMap = {};

        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            final empName = (item['empName'] ?? item['userName'] ?? item['UserName'] ??
                item['fullName'] ?? item['FullName'] ?? item['name'] ?? item['Name'] ?? '').toString().trim();
            final deptName = (item['deptName'] ?? item['departmentName'] ?? item['DepartmentName'] ??
                item['department'] ?? item['dept'] ?? '').toString().trim();
            if (empName.isNotEmpty) {
              employeeSet.add(empName);
              if (deptName.isNotEmpty) {
                departmentSet.add(deptName);
                empDeptMap[empName] = deptName;
              }
            }
          }
        }

        final List<String> employees = ['All', ...employeeSet.toList()..sort()];
        final List<String> departments = ['All', ...departmentSet.toList()..sort()];

        if (mounted) {
          setState(() {
            _employeeOptions = employees;
            _departmentOptions = departments;
            _empDeptMap = empDeptMap;
            _loadingFilters = false;
          });
        }
      } else {
        throw Exception('Failed to load filters: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ _fetchFilters error: $e');
      if (mounted) {
        setState(() {
          _filterError = 'Failed to load filters. Using default data.';
          _loadingFilters = false;
          _employeeOptions = ['All', 'Bo Polin', 'Sophea Keo', 'Vannak Pen', 'Dara Mao'];
          _departmentOptions = ['All', 'IT Dept', 'Engineering', 'IT Support', 'HR', 'Admin'];
        });
      }
    }
  }

  Future<void> _fetchLeaveRequests() async {
    try {
      final token = await AuthService.getToken();
      final headers = {
        'Authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      };

      final response = await http.get(
        Uri.parse('$_baseUrl/api/leave/GetAllLeaveRequests?status=All'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> raw = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['Data'] ?? decoded['result'] ?? decoded['items'] ?? []);

        if (raw.isNotEmpty) {
          final loadedRecords = raw.map((item) =>
              LeaveDecisionRecord.fromJson(item as Map<String, dynamic>, _empDeptMap)).toList();
          if (mounted) {
            setState(() {
              allLeaveDecisions = loadedRecords;
            });
          }
        } else {
          if (mounted && allLeaveDecisions.isEmpty) {
            setState(() {
              allLeaveDecisions = _getSampleData();
            });
          }
        }
      } else {
        if (mounted && allLeaveDecisions.isEmpty) {
          setState(() {
            allLeaveDecisions = _getSampleData();
          });
        }
      }
    } catch (e) {
      debugPrint('❌ _fetchLeaveRequests error: $e');
      if (mounted && allLeaveDecisions.isEmpty) {
        setState(() {
          allLeaveDecisions = _getSampleData();
        });
      }
    }
  }

  List<LeaveDecisionRecord> _getSampleData() {
    return [
      LeaveDecisionRecord(
        id: 'LV-2026-001',
        requester: 'Sophea Keo',
        department: 'Engineering',
        requestDate: '28 Apr 2026',
        leavePeriod: '15 Apr 2026 – 17 Apr 2026',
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
      LeaveDecisionRecord(
        id: 'LV-2026-003',
        requester: 'Bo Polin',
        department: 'IT Dept',
        requestDate: '01 May 2026',
        leavePeriod: '05 May 2026',
        leaveType: 'Personal Leave',
        reason: 'Urgent matters',
        remarks: '',
        status: 'Pending',
        approver: 'Dara Mao',
      ),
    ];
  }

  Future<void> _handleDecision(LeaveDecisionRecord record, String newStatus) async {
    if (record.status != 'Pending') return;

    try {
      final token = await AuthService.getToken();
      final headers = {
        'Authorization': 'Bearer ${token ?? ''}',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final payload = {
        'id': record.id,
        'status': newStatus,
        'approvedBy': 'Current User',
        'approvedDate': DateTime.now().toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$_baseUrl/api/leave/UpdateLeaveStatus'),
        headers: headers,
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          final index = allLeaveDecisions.indexWhere((r) => r.id == record.id);
          if (index != -1) {
            allLeaveDecisions[index].status = newStatus;
          }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Request ${record.id} has been $newStatus'),
            backgroundColor: newStatus == 'Approved' ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
          ));
        }
      } else {
        throw Exception('Failed to update status');
      }
    } catch (e) {
      debugPrint('❌ _handleDecision error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to update status. Please try again.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredRecords = allLeaveDecisions.where((record) {
      final matchesSearch = searchQuery.isEmpty ||
          record.requester.toLowerCase().contains(searchQuery.toLowerCase()) ||
          record.id.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesUser = selectedUser == 'All' || record.requester == selectedUser;
      final matchesDept = selectedDept == 'All' || record.department == selectedDept;
      final matchesStatus = selectedStatus == 'All' || record.status == selectedStatus;

      bool matchesYear = selectedYear == 'All';
      bool matchesMonth = selectedMonth == 'All';

      if (selectedYear != 'All' || selectedMonth != 'All') {
        try {
          final dateParts = record.requestDate.split(' ');
          if (dateParts.length >= 3) {
            final year = dateParts[2];
            final month = dateParts[1];
            if (selectedYear != 'All') matchesYear = year == selectedYear;
            if (selectedMonth != 'All') {
              final monthNum = _getMonthNumber(month);
              final selectedMonthNum = _getMonthNumber(_getMonthAbbr(selectedMonth));
              matchesMonth = monthNum == selectedMonthNum;
            }
          }
        } catch (e) {
          debugPrint('Date filter error: $e');
        }
      }

      return matchesSearch && matchesUser && matchesDept && matchesStatus && matchesYear && matchesMonth;
    }).toList();

    final totalPages = filteredRecords.isEmpty ? 1 : (filteredRecords.length / _itemsPerPage).ceil().clamp(1, 999);
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final paginatedRecords = filteredRecords.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE DECISIONS',
          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.8),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ],
      child: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    child: _buildFilterGrid(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
                    child: Row(
                      children: [
                        const Text(
                          'RECENT REQUESTS',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 1),
                        ),
                        const Spacer(),
                        Text(
                          '${filteredRecords.length} record${filteredRecords.length == 1 ? '' : 's'}',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  if (_loadingFilters)
                    const Center(child: CircularProgressIndicator())
                  else if (paginatedRecords.isEmpty)
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inbox_outlined, size: 40, color: Colors.grey.shade300),
                          const SizedBox(height: 8),
                          const Text('No records found.',
                              style: TextStyle(fontSize: 13, color: Colors.blueGrey)),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: paginatedRecords.length,
                      itemBuilder: (_, i) => _buildLeaveCard(paginatedRecords[i]),
                    ),
                  if (filteredRecords.isNotEmpty)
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(26), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        onChanged: (value) => setState(() { searchQuery = value; _currentPage = 1; }),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey, size: 20),
          hintText: 'Search requester or ID...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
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
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15, offset: const Offset(0, 8))],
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildAnimatedDropdown(
                label: 'REQUESTER', value: selectedUser, options: _employeeOptions,
                icon: Icons.person_outline, loading: _loadingFilters,
                onSelect: (v) => setState(() { selectedUser = v; _currentPage = 1; }),
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildAnimatedDropdown(
                label: 'DEPARTMENT', value: selectedDept, options: _departmentOptions,
                icon: Icons.business_outlined, loading: _loadingFilters,
                onSelect: (v) => setState(() { selectedDept = v; _currentPage = 1; }),
              )),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAnimatedDropdown(
                label: 'MONTH', value: selectedMonth,
                options: const ['All', 'January', 'February', 'March', 'April', 'May', 'June',
                  'July', 'August', 'September', 'October', 'November', 'December'],
                icon: Icons.calendar_today,
                onSelect: (v) => setState(() { selectedMonth = v; _currentPage = 1; }),
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildAnimatedDropdown(
                label: 'YEAR', value: selectedYear,
                options: const ['All', '2024', '2025', '2026', '2027'],
                icon: Icons.history,
                onSelect: (v) => setState(() { selectedYear = v; _currentPage = 1; }),
              )),
            ],
          ),
          const SizedBox(height: 12),
          _buildAnimatedDropdown(
            label: 'STATUS', value: selectedStatus,
            options: const ['All', 'Pending', 'Approved', 'Rejected'],
            icon: Icons.flag_outlined,
            onSelect: (v) => setState(() { selectedStatus = v; _currentPage = 1; }),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedDropdown({
    required String label,
    required String value,
    required List<String> options,
    required IconData icon,
    required void Function(String) onSelect,
    bool loading = false,
  }) {
    if (loading) return _buildShimmerDropdown();
    final isActive = value != 'All';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5)),
        ),
        GestureDetector(
          onTap: () => _showDropdownSheet(title: label, options: options, selected: value, icon: icon, onSelect: onSelect),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isActive ? primaryBlue.withAlpha(10) : surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isActive ? primaryBlue.withAlpha(102) : borderLight, width: isActive ? 1.5 : 1),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: isActive ? primaryBlue : Colors.grey.shade400),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(value,
                    style: TextStyle(fontSize: 13, fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                        color: isActive ? const Color(0xFF1A1A2E) : Colors.grey.shade400),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  width: 26, height: 26,
                  decoration: BoxDecoration(
                    color: isActive ? primaryBlue.withAlpha(26) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(Icons.keyboard_arrow_down_rounded, size: 18,
                      color: isActive ? primaryBlue : Colors.grey.shade400),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 10, width: 80, margin: const EdgeInsets.only(left: 2, bottom: 6), color: Colors.grey.shade200),
        Container(
          height: 44,
          decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderLight)),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: 8),
                Text('Loading...', style: TextStyle(fontSize: 13, color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDropdownSheet({
    required String title, required List<String> options, required String selected,
    required IconData icon, required void Function(String) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String sheetSearch = '';
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = options.where((item) => item.toLowerCase().contains(sheetSearch.toLowerCase())).toList();
            return Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Container(width: 40, height: 4,
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        Container(width: 32, height: 32,
                          decoration: BoxDecoration(color: primaryBlue.withAlpha(26), borderRadius: BorderRadius.circular(8)),
                          child: Icon(icon, color: primaryBlue, size: 17),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text('Select $title',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)))),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(width: 30, height: 30,
                            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                            child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (options.length > 5)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        height: 42, padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, size: 17, color: Colors.grey.shade400),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                onChanged: (q) => setSheetState(() => sheetSearch = q),
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'Search...', hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                                  border: InputBorder.none, isDense: true,
                                ),
                              ),
                            ),
                            if (sheetSearch.isNotEmpty)
                              GestureDetector(onTap: () => setSheetState(() => sheetSearch = ''),
                                  child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade400)),
                          ],
                        ),
                      ),
                    ),
                  if (options.length > 5) const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Row(
                      children: [
                        Text('${filtered.length} result${filtered.length == 1 ? '' : 's'}',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                        if (selected != 'All') ...[
                          const Spacer(),
                          GestureDetector(
                            onTap: () { onSelect('All'); Navigator.pop(context); },
                            child: Text('Clear selection',
                                style: TextStyle(fontSize: 11, color: primaryBlue, fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline, decorationColor: primaryBlue)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade100),
                  Flexible(
                    child: filtered.isEmpty
                        ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(children: [
                        Icon(Icons.search_off_rounded, size: 36, color: Colors.grey.shade300),
                        const SizedBox(height: 8),
                        Text('No results found', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                      ]),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isSelected = item == selected;
                        final initial = item.isNotEmpty ? item[0].toUpperCase() : '?';
                        return InkWell(
                          onTap: () { onSelect(item); Navigator.pop(context); },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? primaryBlue.withAlpha(15) : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected ? Border.all(color: primaryBlue.withAlpha(64)) : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38, height: 38,
                                  decoration: BoxDecoration(
                                    color: isSelected ? primaryBlue.withAlpha(38) : Colors.grey.shade100,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: isSelected ? primaryBlue.withAlpha(76) : Colors.grey.shade200),
                                  ),
                                  child: Center(child: Text(initial,
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold,
                                          color: isSelected ? primaryBlue : Colors.grey.shade500))),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(item,
                                    style: TextStyle(fontSize: 13.5, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                        color: isSelected ? primaryBlue : const Color(0xFF2D2D2D)),
                                    overflow: TextOverflow.ellipsis)),
                                if (isSelected)
                                  Container(
                                    width: 22, height: 22,
                                    decoration: const BoxDecoration(color: primaryBlue, shape: BoxShape.circle),
                                    child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLeaveCard(LeaveDecisionRecord record) {
    Color statusColor;
    switch (record.status) {
      case 'Approved': statusColor = Colors.green; break;
      case 'Rejected': statusColor = Colors.red; break;
      default: statusColor = Colors.orange;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 10, offset: const Offset(0, 4))],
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
                    backgroundColor: primaryBlue.withAlpha(26),
                    child: Text(
                      record.requester.isNotEmpty ? record.requester[0] : '?',
                      style: const TextStyle(color: primaryBlue, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(record.requester,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text(record.id,
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                    ]),
                  ),
                  _buildStatusBadge(record.status, statusColor),
                ],
              ),
              const Divider(height: 20, thickness: 0.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoTile('LEAVE TYPE', record.leaveType),
                  Expanded(child: _infoTile('PERIOD', record.leavePeriod)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // INFO Button — navigates to LeaveReviewPage (same as LeaveStatusPage)
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LeaveReviewPage(
                            item: _recordToMap(record),
                          ),
                        ),
                      );
                      if (result == true && mounted) {
                        _fetchLeaveRequests();
                      }
                    },
                    child: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0284C7).withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBAE6FD), width: 1.2),
                      ),
                      child: const Icon(Icons.info, color: Color(0xFF0284C7), size: 18),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // DELETE Button
                  GestureDetector(
                    onTap: () => showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: const Text('Delete Record',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        content: Text('Are you sure you want to delete ${record.id}?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              setState(() => allLeaveDecisions.remove(record));
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Record deleted successfully')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red, elevation: 0),
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                    child: Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFEF4444).withAlpha(60), width: 1.2),
                      ),
                      child: const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFEF4444), size: 18),
                    ),
                  ),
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
          color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10))),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('REQUEST INFO',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: primaryBlue, letterSpacing: 1)),
                  _buildStatusBadge(record.status,
                      record.status == 'Approved' ? Colors.green : (record.status == 'Rejected' ? Colors.red : Colors.orange)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(record.id,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
                  const SizedBox(height: 20),
                  _buildDetailGrid(record),
                  const SizedBox(height: 20),
                  _buildNoteBox('REASON', record.reason),
                  const SizedBox(height: 12),
                  _buildNoteBox('REMARKS', record.remarks.isNotEmpty ? record.remarks : 'No remarks provided.'),
                  const SizedBox(height: 30),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
              decoration: const BoxDecoration(
                  color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFF1F5F9)))),
              child: record.status == 'Pending'
                  ? Row(
                children: [
                  Expanded(child: _actionButton('Reject', Colors.red,
                          () { _handleDecision(record, 'Rejected'); Navigator.pop(context); })),
                  const SizedBox(width: 12),
                  Expanded(child: _actionButton('Approve', Colors.green,
                          () { _handleDecision(record, 'Approved'); Navigator.pop(context); })),
                ],
              )
                  : SizedBox(
                width: double.infinity,
                child: _actionButton('Close Detail', Colors.blueGrey, () => Navigator.pop(context)),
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
      decoration: BoxDecoration(
          color: surfaceColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: borderLight)),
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
    return Row(children: [
      Expanded(child: _minimalTile(l1, v1)),
      if (l2.isNotEmpty) Expanded(child: _minimalTile(l2, v2)),
    ]);
  }

  Widget _minimalTile(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.blueGrey)),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
    ]);
  }

  Widget _buildNoteBox(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.grey)),
      const SizedBox(height: 6),
      Container(
        width: double.infinity, padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderLight)),
        child: Text(value, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4)),
      ),
    ]);
  }

  Widget _actionButton(String label, Color color, VoidCallback onTap) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
            backgroundColor: color, foregroundColor: Colors.white,
            elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(),
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(color: Colors.grey.shade400, fontSize: 9, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
    ]);
  }
}

// DATA MODEL
class LeaveDecisionRecord {
  final String id;
  final String requester;
  final String department;
  final String requestDate;
  final String leavePeriod;
  final String leaveType;
  final String reason;
  final String remarks;
  final String approver;
  String status;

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

  factory LeaveDecisionRecord.fromJson(Map<String, dynamic> json,
      Map<String, String> empDeptMap) {
    final requesterName = json['empName']?.toString() ??
        json['userName']?.toString() ??
        json['requester']?.toString() ??
        'Unknown';

    final department = empDeptMap[requesterName] ??
        json['department']?.toString() ??
        json['deptName']?.toString() ??
        'N/A';

    return LeaveDecisionRecord(
      id: json['id']?.toString() ??
          json['leaveId']?.toString() ??
          json['requestId']?.toString() ??
          'N/A',
      requester: requesterName,
      department: department,
      requestDate: _formatDate(json['requestDate']),
      leavePeriod: _formatLeavePeriod(json['startDate'], json['endDate']),
      leaveType: json['leaveType']?.toString() ??
          json['timeOffType']?.toString() ??
          'N/A',
      reason: json['reason']?.toString() ??
          json['reasonCode']?.toString() ??
          'N/A',
      remarks: json['remarks']?.toString() ??
          json['comments']?.toString() ??
          '',
      status: json['status']?.toString() ??
          json['appStatus']?.toString() ??
          'Pending',
      approver: json['approver']?.toString() ??
          json['approverName']?.toString() ??
          'Pending',
    );
  }

  static String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dt = DateTime.parse(date.toString());
      return '${dt.day} ${_getMonthAbbr(dt.month)} ${dt.year}';
    } catch (e) {
      return date.toString();
    }
  }

  static String _formatLeavePeriod(dynamic start, dynamic end) {
    if (start == null) return 'N/A';
    final startStr = _formatDate(start);
    if (end == null || start == end) return startStr;
    return '$startStr – ${_formatDate(end)}';
  }

  static String _getMonthAbbr(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}