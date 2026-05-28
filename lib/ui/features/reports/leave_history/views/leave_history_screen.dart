import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';
import '../../../leave/leave_decision/review_leave_decision/views/review_leave_decision_screen.dart';

class LeaveHistoryPage extends StatefulWidget {
  const LeaveHistoryPage({super.key});

  @override
  State<LeaveHistoryPage> createState() => _LeaveHistoryPageState();
}

class _LeaveHistoryPageState extends State<LeaveHistoryPage>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedCardIds = {};

  int _currentPage = 1;
  final int _itemsPerPage = 3;

  // ── Design Tokens ───────────────────────────────────────────────
  static const Color _ink        = Color(0xFF0F172A);
  static const Color _slate      = Color(0xFF64748B);
  static const Color _slateLight = Color(0xFF94A3B8);
  static const Color _accent     = Color(0xFF185FA5);
  static const Color _accentSoft = Color(0xFFE6F1FB);
  static const Color _surface    = Color(0xFFF8FAFC);
  static const Color _surfaceMid = Color(0xFFF1F5F9);
  static const Color _border     = Color(0xFFE2E8F0);
  static const Color _cardBg     = Color(0xFFFFFFFF);

  // Status colors — semantic ramps
  static const Color _green     = Color(0xFF3B6D11);
  static const Color _greenBg   = Color(0xFFEAF3DE);
  static const Color _amber     = Color(0xFF854F0B);
  static const Color _amberBg   = Color(0xFFFAEEDA);
  static const Color _red       = Color(0xFFA32D2D);
  static const Color _redBg     = Color(0xFFFCEBEB);
  static const Color _purple    = Color(0xFF3C3489);
  static const Color _purpleBg  = Color(0xFFEEEDFE);

  // ── API ─────────────────────────────────────────────────────────
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  List<Map<String, dynamic>> _leaveData        = [];
  List<String> _employeeOptions                = ['Employee'];
  List<String> _departmentOptions              = ['Department'];
  List<String> _leaveTypeOptions               = ['Leave Type'];
  bool _loadingData    = true;
  bool _loadingFilters = true;

  // ── Filter State ────────────────────────────────────────────────
  String _selectedEmployee  = 'Employee';
  String _selectedDept      = 'Department';
  String _selectedLeaveType = 'Leave Type';
  String _selectedYear      = 'Year';
  String _selectedMonth     = 'Month';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() => _currentPage = 1));
    _fetchFilters();
    _fetchLeaveHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── FETCH FILTERS ───────────────────────────────────────────────
  Future<void> _fetchFilters() async {
    setState(() => _loadingFilters = true);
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

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> raw = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['Data'] ??
            decoded['employees'] ?? decoded['Employees'] ??
            decoded['result'] ?? decoded['Result'] ?? []);

        final Set<String> employeeSet   = {};
        final Set<String> departmentSet = {};

        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            final empName = (item['empName'] ?? item['userName'] ??
                item['UserName'] ?? item['fullName'] ??
                item['FullName'] ?? item['name'] ?? item['Name'] ?? '')
                .toString().trim();
            final deptName = (item['deptName'] ?? item['departmentName'] ??
                item['DepartmentName'] ?? item['department'] ??
                item['dept'] ?? '').toString().trim();
            if (empName.isNotEmpty) {
              employeeSet.add(empName);
              if (deptName.isNotEmpty) departmentSet.add(deptName);
            }
          }
        }

        if (mounted) {
          setState(() {
            _employeeOptions   = ['Employee',   ...employeeSet.toList()..sort()];
            _departmentOptions = ['Department', ...departmentSet.toList()..sort()];
          });
        }
      }

      final leaveTypesRes = await http.get(
        Uri.parse('$_baseUrl/api/Master/AttributeRule/GetAll'),
        headers: headers,
      ).timeout(const Duration(seconds: 20));

      if (leaveTypesRes.statusCode == 200) {
        final dynamic decoded = jsonDecode(leaveTypesRes.body);
        List<dynamic> all = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['result'] ?? decoded['items'] ?? []);

        final types = all.where((item) {
          final m      = item as Map<String, dynamic>;
          final type   = (m['type']   ?? m['Type']   ?? '').toString();
          final active = (m['active'] ?? m['Active'] ?? 'Y').toString();
          return type == 'AbsenceType' && active == 'Y';
        }).map((e) {
          final m = e as Map<String, dynamic>;
          return (m['description'] ?? m['Description'] ??
              m['name'] ?? m['Name'] ?? '').toString();
        }).where((s) => s.isNotEmpty).toList();

        if (mounted) {
          setState(() {
            _leaveTypeOptions = ['Leave Type', ...types];
            _loadingFilters   = false;
          });
        }
      } else {
        if (mounted) setState(() => _loadingFilters = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _employeeOptions   = ['Employee',   'Bo Polin', 'Sokha Ly', 'Dara Keo', 'Malis Chan'];
          _departmentOptions = ['Department', 'IT', 'HR', 'Design', 'Engineering'];
          _leaveTypeOptions  = ['Leave Type', 'Annual Leave', 'Sick Leave', 'Emergency Leave', 'Maternity Leave'];
          _loadingFilters    = false;
        });
      }
    }
  }

  // ── FETCH LEAVE HISTORY ─────────────────────────────────────────
  Future<void> _fetchLeaveHistory() async {
    setState(() => _loadingData = true);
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
            : (decoded['data'] ?? decoded['Data'] ??
            decoded['result'] ?? decoded['items'] ?? []);

        final records = <Map<String, dynamic>>[];
        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            final r = _parseLeaveRecord(item);
            if (r.isNotEmpty) records.add(r);
          }
        }

        if (mounted) setState(() { _leaveData = records; _loadingData = false; });
      } else {
        if (mounted) setState(() { _leaveData = _getMockData(); _loadingData = false; });
      }
    } catch (_) {
      if (mounted) setState(() { _leaveData = _getMockData(); _loadingData = false; });
    }
  }

  Map<String, dynamic> _parseLeaveRecord(Map<String, dynamic> json) {
    final startDate = json['startDate'] != null
        ? DateTime.tryParse(json['startDate'].toString()) : null;
    final endDate = json['endDate'] != null
        ? DateTime.tryParse(json['endDate'].toString()) : null;

    String leavePeriod = '';
    String leaveRange  = '';

    if (startDate != null) {
      if (endDate != null && endDate != startDate) {
        final days = endDate.difference(startDate).inDays + 1;
        leavePeriod = '$days Day${days > 1 ? 's' : ''}';
        leaveRange  = '${_formatDate(startDate)} – ${_formatDate(endDate)}';
      } else {
        leavePeriod = '1 Day';
        leaveRange  = _formatDate(startDate);
      }
    }

    return {
      'id':           json['id']?.toString()         ?? json['leaveId']?.toString()     ?? 'N/A',
      'name':         json['empName']?.toString()     ?? json['userName']?.toString()    ?? 'Unknown',
      'role':         json['position']?.toString()    ?? json['jobTitle']?.toString()    ?? 'Staff',
      'department':   json['deptName']?.toString()    ?? json['departmentName']?.toString() ?? '',
      'status':       json['status']?.toString()      ?? json['appStatus']?.toString()   ?? 'Pending',
      'requestDate':  _formatDate(json['requestDate']),
      'leavePeriod':  leavePeriod,
      'leaveRange':   leaveRange,
      'approvedDate': json['approvedDate'] != null    ? _formatDate(json['approvedDate']) : '—',
      'leaveType':    json['leaveType']?.toString()   ?? json['timeOffType']?.toString() ?? 'Leave',
      'reason':       json['reason']?.toString()      ?? json['reasonCode']?.toString()  ?? 'Not specified',
      'remarks':      json['remarks']?.toString()     ?? json['comments']?.toString()    ?? 'No remarks provided.',
      'penalty':      json['penalty']?.toString()     ?? '0',
    };
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dt = DateTime.parse(date.toString());
      const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
    } catch (_) { return date.toString(); }
  }

  List<Map<String, dynamic>> _getMockData() => [
    {
      'id': '665', 'name': 'Porlinh', 'role': 'Developer', 'department': 'IT',
      'status': 'Approved', 'requestDate': '31 Mar 2026',
      'leavePeriod': '1.5 Days', 'leaveRange': '17 Apr – 18 Apr 2026',
      'approvedDate': '02 Apr 2026', 'leaveType': 'Annual Leave',
      'reason': 'Visit Home',
      'remarks': 'Dear Boss/Head/Senior, Please allow me to take a few days off. Thank you.',
      'penalty': '0',
    },
    {
      'id': '666', 'name': 'Sokha Ly', 'role': 'Designer', 'department': 'Design',
      'status': 'Approved', 'requestDate': '01 Apr 2026',
      'leavePeriod': '3 Days', 'leaveRange': '05 Apr – 07 Apr 2026',
      'approvedDate': '03 Apr 2026', 'leaveType': 'Sick Leave',
      'reason': 'Medical Treatment',
      'remarks': 'I need to attend a medical appointment and require a few days to recover.',
      'penalty': '0',
    },
    {
      'id': '667', 'name': 'Dara Keo', 'role': 'Backend Dev', 'department': 'Engineering',
      'status': 'Pending', 'requestDate': '05 Apr 2026',
      'leavePeriod': '2 Days', 'leaveRange': '10 Apr – 11 Apr 2026',
      'approvedDate': '—', 'leaveType': 'Annual Leave',
      'reason': 'Family Event',
      'remarks': "Attending my sister's wedding ceremony. Kindly approve my leave request.",
      'penalty': '0',
    },
    {
      'id': '668', 'name': 'Malis Chan', 'role': 'HR Manager', 'department': 'HR',
      'status': 'Rejected', 'requestDate': '07 Apr 2026',
      'leavePeriod': '1 Day', 'leaveRange': '12 Apr 2026',
      'approvedDate': '08 Apr 2026', 'leaveType': 'Emergency Leave',
      'reason': 'Personal Matter',
      'remarks': 'I have an urgent personal matter to attend to and need one day off.',
      'penalty': '1',
    },
  ];

  // ── Filtering ───────────────────────────────────────────────────
  List<Map<String, dynamic>> get _allFiltered {
    final q = _searchController.text.toLowerCase();
    return _leaveData.where((e) {
      final matchSearch = q.isEmpty ||
          (e['name']      as String).toLowerCase().contains(q) ||
          (e['leaveType'] as String).toLowerCase().contains(q) ||
          (e['status']    as String).toLowerCase().contains(q) ||
          (e['reason']    as String).toLowerCase().contains(q);

      final matchEmployee  = _selectedEmployee  == 'Employee'   || e['name']       == _selectedEmployee;
      final matchDept      = _selectedDept      == 'Department' || e['department'] == _selectedDept;
      final matchLeaveType = _selectedLeaveType == 'Leave Type' || e['leaveType']  == _selectedLeaveType;
      final matchYear      = _selectedYear      == 'Year'       || (e['requestDate']?.contains(_selectedYear)  ?? false);
      final matchMonth     = _selectedMonth     == 'Month'      || (e['requestDate']?.contains(_selectedMonth) ?? false);

      return matchSearch && matchEmployee && matchDept && matchLeaveType && matchYear && matchMonth;
    }).toList();
  }

  List<Map<String, dynamic>> get _pagedFiltered {
    final filtered = _allFiltered;
    final start    = (_currentPage - 1) * _itemsPerPage;
    if (start >= filtered.length) return [];
    return filtered.skip(start).take(_itemsPerPage).toList();
  }

  // ── Status update ────────────────────────────────────────────────
  Future<void> _updateStatus(Map<String, dynamic> item, String newStatus) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/leave/UpdateLeaveStatus'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'id': item['id'], 'status': newStatus,
          'approvedBy': 'Current User',
          'approvedDate': DateTime.now().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final idx = _leaveData.indexWhere((e) => e['id'] == item['id']);
        if (idx != -1) {
          setState(() {
            _leaveData[idx]['status'] = newStatus;
            if (newStatus == 'Approved') {
              _leaveData[idx]['approvedDate'] = _formatDate(DateTime.now());
            }
          });
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Request ${item['id']} has been $newStatus'),
            backgroundColor: newStatus == 'Approved' ? _green : _red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ));
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to update status. Please try again.'),
          backgroundColor: _red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  _StatusConfig _statusConfig(String status) {
    switch (status) {
      case 'Approved': return _StatusConfig(_green, _greenBg, Icons.check_circle_rounded);
      case 'Pending':  return _StatusConfig(_amber, _amberBg, Icons.access_time_rounded);
      case 'Rejected': return _StatusConfig(_red,   _redBg,   Icons.cancel_rounded);
      default:         return _StatusConfig(_slate,  _surface, Icons.help_outline_rounded);
    }
  }

  Color _avatarColor(String name) {
    const palette = [
      Color(0xFF185FA5), Color(0xFF0F6E56), Color(0xFFBA7517),
      Color(0xFFA32D2D), Color(0xFF534AB7), Color(0xFF3B6D11),
    ];
    return name.isNotEmpty ? palette[name.codeUnitAt(0) % palette.length] : palette[0];
  }

  List<String> get _yearOptions  => ['Year',  '2024', '2025', '2026', '2027'];
  List<String> get _monthOptions => ['Month', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  Route<T> _instantRoute<T>(Widget page) => PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  );

  // ═══════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final pagedItems = _pagedFiltered;
    final totalPages = _allFiltered.isEmpty
        ? 1
        : (_allFiltered.length / _itemsPerPage).ceil();

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE HISTORY',
          style: TextStyle(
            color: Colors.white, fontSize: 14,
            fontWeight: FontWeight.w600, letterSpacing: 1.0,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 17),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        const SizedBox(width: 4),
      ],
      child: Column(
        children: [
          // Filter panel
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: _buildFilterPanel(),
          ),
          // Records
          Expanded(
            child: _loadingData
                ? const Center(child: CircularProgressIndicator())
                : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: _buildSectionHeader(),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: pagedItems.isEmpty
                            ? _buildEmptyState()
                            : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                          itemCount: pagedItems.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final item   = pagedItems[i];
                            final cardId = item['id'] as String;
                            return _buildLeaveCard(item, cardId,
                                _expandedCardIds.contains(cardId));
                          },
                        ),
                      ),
                      if (totalPages > 1 && _allFiltered.isNotEmpty)
                        _buildPaginationSection(totalPages),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Filter Panel ────────────────────────────────────────────────
  Widget _buildFilterPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(children: [
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: _accentSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.tune_rounded, size: 15, color: _accent),
            ),
            const SizedBox(width: 10),
            const Text('Filter & search',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _ink)),
            const Spacer(),
            _buildResetButton(),
          ]),
          const SizedBox(height: 12),
          // Search
          _buildSearchField(),
          const SizedBox(height: 12),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 12),
          // Row 1
          Row(children: [
            Expanded(child: _filterDropdown(
              label: 'Employee', icon: Icons.person_outline_rounded,
              value: _selectedEmployee, options: _employeeOptions,
              loading: _loadingFilters,
              onTap: () => _showDropdownSheet(
                options: _employeeOptions, selected: _selectedEmployee,
                icon: Icons.person_outline_rounded,
                onSelect: (v) => setState(() { _selectedEmployee = v; _currentPage = 1; }),
              ),
            )),
            const SizedBox(width: 10),
            Expanded(child: _filterDropdown(
              label: 'Department', icon: Icons.business_rounded,
              value: _selectedDept, options: _departmentOptions,
              loading: _loadingFilters,
              onTap: () => _showDropdownSheet(
                options: _departmentOptions, selected: _selectedDept,
                icon: Icons.business_rounded,
                onSelect: (v) => setState(() { _selectedDept = v; _currentPage = 1; }),
              ),
            )),
          ]),
          const SizedBox(height: 10),
          // Row 2
          Row(children: [
            Expanded(child: _filterDropdown(
              label: 'Leave type', icon: Icons.event_note_outlined,
              value: _selectedLeaveType, options: _leaveTypeOptions,
              loading: _loadingFilters,
              onTap: () => _showDropdownSheet(
                options: _leaveTypeOptions, selected: _selectedLeaveType,
                icon: Icons.event_note_outlined,
                onSelect: (v) => setState(() { _selectedLeaveType = v; _currentPage = 1; }),
              ),
            )),
            const SizedBox(width: 10),
            Expanded(child: _filterDropdown(
              label: 'Year', icon: Icons.flag_outlined,
              value: _selectedYear, options: _yearOptions,
              onTap: () => _showDropdownSheet(
                options: _yearOptions, selected: _selectedYear,
                icon: Icons.flag_outlined,
                onSelect: (v) => setState(() { _selectedYear = v; _currentPage = 1; }),
              ),
            )),
          ]),
          const SizedBox(height: 10),
          // Row 3 – full width month
          _filterDropdown(
            label: 'Month', icon: Icons.calendar_today_outlined,
            value: _selectedMonth, options: _monthOptions,
            fullWidth: true,
            onTap: () => _showDropdownSheet(
              options: _monthOptions, selected: _selectedMonth,
              icon: Icons.calendar_today_outlined,
              onSelect: (v) => setState(() { _selectedMonth = v; _currentPage = 1; }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<String> options,
    required VoidCallback onTap,
    bool loading   = false,
    bool fullWidth = false,
  }) {
    final defaults = {'Employee', 'Department', 'Leave Type', 'Month', 'Year'};
    final isActive = !defaults.contains(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: const TextStyle(
                fontSize: 9, fontWeight: FontWeight.w600,
                color: _slateLight, letterSpacing: 0.6)),
        const SizedBox(height: 5),
        loading
            ? _loadingDropdown()
            : GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: fullWidth ? double.infinity : null,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: isActive ? _accentSoft : _surfaceMid,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: isActive ? _accent.withAlpha(90) : _border,
                width: isActive ? 1.2 : 0.8,
              ),
            ),
            child: Row(children: [
              Icon(icon, size: 14,
                  color: isActive ? _accent : _slateLight),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                    color: isActive ? _ink : _slate,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16,
                  color: isActive ? _accent : _slateLight),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _loadingDropdown() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: _surfaceMid,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _border, width: 0.8),
      ),
      child: const Center(
        child: SizedBox(width: 14, height: 14,
            child: CircularProgressIndicator(strokeWidth: 1.5)),
      ),
    );
  }

  // ── Bottom sheet dropdown ────────────────────────────────────────
  void _showDropdownSheet({
    required List<String> options,
    required String selected,
    required IconData icon,
    required void Function(String) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setSS) {
            final filtered = options
                .where((o) => o.toLowerCase().contains(query.toLowerCase()))
                .toList();

            return Container(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.72),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 4),
                      width: 36, height: 3.5,
                      decoration: BoxDecoration(
                          color: const Color(0xFFDDE2E8),
                          borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  // Title row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                    child: Row(children: [
                      Container(
                        width: 30, height: 30,
                        decoration: BoxDecoration(
                            color: _accentSoft,
                            borderRadius: BorderRadius.circular(8)),
                        child: Icon(icon, color: _accent, size: 15),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                          child: Text('Select option',
                              style: TextStyle(fontSize: 14,
                                  fontWeight: FontWeight.w600, color: _ink))),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                              color: _surfaceMid,
                              borderRadius: BorderRadius.circular(7)),
                          child: const Icon(Icons.close_rounded, size: 15, color: _slate),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  // Search (only for large lists)
                  if (options.length > 8)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: _surfaceMid,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: _border, width: 0.8),
                        ),
                        child: Row(children: [
                          const Icon(Icons.search_rounded, size: 15, color: _slateLight),
                          const SizedBox(width: 7),
                          Expanded(
                            child: TextField(
                              onChanged: (v) => setSS(() => query = v),
                              style: const TextStyle(fontSize: 13),
                              decoration: InputDecoration(
                                hintText: 'Search…',
                                hintStyle: const TextStyle(
                                    fontSize: 13, color: _slateLight),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          if (query.isNotEmpty)
                            GestureDetector(
                              onTap: () => setSS(() => query = ''),
                              child: const Icon(Icons.close_rounded,
                                  size: 14, color: _slateLight),
                            ),
                        ]),
                      ),
                    ),
                  if (options.length > 8) const SizedBox(height: 8),
                  // Count + clear row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 6),
                    child: Row(children: [
                      Text('${filtered.length} result${filtered.length != 1 ? 's' : ''}',
                          style: const TextStyle(fontSize: 11, color: _slateLight)),
                      if (!{'Employee','Department','Leave Type','Month','Year'}
                          .contains(selected)) ...[
                        const Spacer(),
                        GestureDetector(
                          onTap: () { onSelect(selected); Navigator.pop(ctx); },
                          child: const Text('Clear',
                              style: TextStyle(fontSize: 11, color: _accent,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline)),
                        ),
                      ],
                    ]),
                  ),
                  const Divider(height: 1, color: _border),
                  Flexible(
                    child: filtered.isEmpty
                        ? Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(children: [
                        Icon(Icons.search_off_rounded,
                            size: 32, color: Colors.grey.shade300),
                        const SizedBox(height: 8),
                        const Text('No results found',
                            style: TextStyle(fontSize: 13, color: _slateLight)),
                      ]),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final opt        = filtered[i];
                        final isSelected = opt == selected;
                        return InkWell(
                          onTap: () { onSelect(opt); Navigator.pop(ctx); },
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 2),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? _accentSoft : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                              border: isSelected
                                  ? Border.all(color: _accent.withAlpha(70))
                                  : null,
                            ),
                            child: Row(children: [
                              Container(
                                width: 34, height: 34,
                                decoration: BoxDecoration(
                                  color: isSelected ? _accentSoft : _surfaceMid,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: isSelected
                                          ? _accent.withAlpha(80) : _border,
                                      width: 0.8),
                                ),
                                child: Center(
                                  child: Text(
                                    opt.isNotEmpty ? opt[0].toUpperCase() : '?',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? _accent : _slate),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Text(opt,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.w600 : FontWeight.w400,
                                        color: isSelected ? _accent : _ink),
                                    overflow: TextOverflow.ellipsis),
                              ),
                              if (isSelected)
                                Container(
                                  width: 20, height: 20,
                                  decoration: BoxDecoration(
                                      color: _accent, shape: BoxShape.circle),
                                  child: const Icon(Icons.check_rounded,
                                      size: 12, color: Colors.white),
                                ),
                            ]),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(ctx).padding.bottom + 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search by name, type, status…',
        hintStyle: const TextStyle(fontSize: 13, color: _slateLight),
        prefixIcon: const Icon(Icons.search_rounded, size: 17, color: _slateLight),
        fillColor: _surfaceMid,
        filled: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide.none,
        ),
      ),
      style: const TextStyle(fontSize: 13),
    );
  }

  Widget _buildResetButton() {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: _red,
        backgroundColor: _redBg,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      onPressed: () => setState(() {
        _currentPage       = 1;
        _selectedEmployee  = 'Employee';
        _selectedDept      = 'Department';
        _selectedLeaveType = 'Leave Type';
        _selectedYear      = 'Year';
        _selectedMonth     = 'Month';
        _searchController.clear();
      }),
      icon: const Icon(Icons.refresh_rounded, size: 13),
      label: const Text('Reset',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildSectionHeader() {
    return Align(
      alignment: Alignment.centerLeft,
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500, color: _slate),
          children: [
            const TextSpan(text: 'Leave records '),
            TextSpan(
              text: '(${_allFiltered.length})',
              style: const TextStyle(color: _ink, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaginationSection(int totalPages) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: PaginationWidget(
        currentPage: _currentPage,
        totalPages:  totalPages,
        onPrev:     _currentPage > 1          ? () => setState(() => _currentPage--) : null,
        onNext:     _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
        onPageTap:  (p) => setState(() => _currentPage = p),
      ),
    );
  }

  // ── Leave Card ──────────────────────────────────────────────────
  Widget _buildLeaveCard(
      Map<String, dynamic> item, String cardId, bool isExpanded) {
    final status  = item['status'] as String;
    final cfg     = _statusConfig(status);
    final avatar  = _avatarColor(item['name'] as String);
    final initial = (item['name'] as String)[0].toUpperCase();

    return Container(
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 0.8),
      ),
      child: Column(children: [
        // ── Card Header ──
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: Row(children: [
            // Avatar
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                  color: avatar, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text(initial,
                  style: const TextStyle(color: Colors.white,
                      fontWeight: FontWeight.w600, fontSize: 15))),
            ),
            const SizedBox(width: 11),
            // Name + meta
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['name'] as String,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600, color: _ink)),
                  const SizedBox(height: 2),
                  Row(children: [
                    Text(item['role'] as String,
                        style: const TextStyle(fontSize: 11, color: _slate)),
                    const SizedBox(width: 6),
                    Container(width: 2, height: 2,
                        decoration: const BoxDecoration(
                            color: _slateLight, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('#${item['id']}',
                        style: const TextStyle(fontSize: 11, color: _slateLight)),
                  ]),
                ],
              ),
            ),
            // Review icon
            _buildReviewIcon(context, item),
            const SizedBox(width: 8),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                  color: cfg.bg,
                  borderRadius: BorderRadius.circular(7)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(cfg.icon, size: 11, color: cfg.color),
                const SizedBox(width: 4),
                Text(status,
                    style: TextStyle(color: cfg.color,
                        fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),

        // ── Info Bar ──
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: _border, width: 0.6)),
          child: Row(children: [
            const Icon(Icons.event_note_outlined, size: 13, color: _accent),
            const SizedBox(width: 5),
            Expanded(
              child: Text(item['leaveType'] as String,
                  style: const TextStyle(fontSize: 11,
                      color: _accent, fontWeight: FontWeight.w500)),
            ),
            _metaCell('REQUESTED', item['requestDate'] as String),
            Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                width: 0.8, height: 24, color: _border),
            _metaCell('PERIOD', item['leavePeriod'] as String, accent: true),
          ]),
        ),

        // ── Reason row ──
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Row(children: [
            const Icon(Icons.chat_bubble_outline_rounded,
                size: 12, color: _slateLight),
            const SizedBox(width: 6),
            Expanded(
              child: Text(item['reason'] as String,
                  style: const TextStyle(fontSize: 11, color: _slate),
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 8),
            Text(item['leaveRange'] as String,
                style: const TextStyle(
                    fontSize: 11, color: _accent, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 6),

        // ── Expand toggle ──
        Divider(height: 1, thickness: 0.6, color: _border),
        InkWell(
          onTap: () => setState(() => isExpanded
              ? _expandedCardIds.remove(cardId)
              : _expandedCardIds.add(cardId)),
          borderRadius: isExpanded
              ? BorderRadius.zero
              : const BorderRadius.vertical(bottom: Radius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(children: [
              Text(isExpanded ? 'Hide details' : 'Show details',
                  style: const TextStyle(fontSize: 12,
                      fontWeight: FontWeight.w500, color: _accent)),
              const Spacer(),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: _accent, size: 18),
              ),
            ]),
          ),
        ),

        // ── Expanded section ──
        if (isExpanded) ...[
          Divider(height: 1, thickness: 0.6, color: _border),
          _buildExpandedSection(item),
        ],
      ]),
    );
  }

  Widget _buildReviewIcon(BuildContext context, Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () {
        final leave = LeaveRequest(
          id: item['id'] as String,
          empName: item['name'] as String,
          position: item['role'] as String,
          department: item['department'] as String,
          status: item['status'] as String,
          requestDate: item['requestDate'] as String,
          leavePeriod: item['leavePeriod'] as String,
          leaveRange: item['leaveRange'] as String,
          approvedDate: item['approvedDate'] as String,
          leaveType: item['leaveType'] as String,
          reason: item['reason'] as String,
          remarks: item['remarks'] as String,
          penalty: item['penalty'] as String,
          employee: '', daysTaken: '', leaveDate: '', approvalStatus: '',
        );
        Navigator.push(context,
            _instantRoute(LeaveReviewPage(leave: leave, item: {})));
      },
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
            color: _accentSoft, borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.info_outline_rounded, color: _accent, size: 17),
      ),
    );
  }

  Widget _buildExpandedSection(Map<String, dynamic> item) {
    return Container(
      color: _surface,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(children: [
        _expandRow(
          icon: Icons.check_circle_outline_rounded,
          iconBg: _greenBg, iconColor: _green,
          label: 'Approved date',
          value: item['approvedDate'] as String,
        ),
        const SizedBox(height: 10),
        _expandRow(
          icon: Icons.chat_bubble_outline_rounded,
          iconBg: _purpleBg, iconColor: _purple,
          label: 'Remarks',
          value: item['remarks'] as String,
          multiLine: true,
        ),
        const SizedBox(height: 10),
        _expandRow(
          icon: Icons.warning_amber_rounded,
          iconBg: _redBg, iconColor: _red,
          label: 'Penalty days',
          value: item['penalty'] as String,
        ),
      ]),
    );
  }

  Widget _expandRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    bool multiLine = false,
  }) {
    return Row(
      crossAxisAlignment:
      multiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
              color: iconBg, borderRadius: BorderRadius.circular(7)),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 9, fontWeight: FontWeight.w600,
                      color: _slateLight, letterSpacing: 0.5)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w500, color: _ink)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metaCell(String label, String value, {bool accent = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 9, fontWeight: FontWeight.w600,
                color: _slateLight, letterSpacing: 0.5)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: accent ? _accent : _ink)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          const Text('No records found',
              style: TextStyle(fontSize: 13, color: _slateLight)),
        ],
      ),
    );
  }
}

// ── Helpers ─────────────────────────────────────────────────────────
class _StatusConfig {
  final Color    color;
  final Color    bg;
  final IconData icon;
  const _StatusConfig(this.color, this.bg, this.icon);
}