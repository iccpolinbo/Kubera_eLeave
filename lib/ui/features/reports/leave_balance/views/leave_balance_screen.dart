import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';



class LeaveBalancePage extends StatefulWidget {
  const LeaveBalancePage({super.key});

  @override
  State<LeaveBalancePage> createState() => _LeaveBalancePageState();
}

class _LeaveBalancePageState extends State<LeaveBalancePage> {
  static const Color primaryBlue = Color(0xFF0EA5E9);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  String selectedEmployee = "All";
  String selectedDept = "All";
  String selectedYear = "2026";

  int _currentPage = 1;
  static const int _itemsPerPage = 5;

  // Search controller
  final TextEditingController _searchController = TextEditingController();

  // API Data
  List<String> _employeeOptions = ["All"];
  List<String> _departmentOptions = ["All"];
  List<Map<String, dynamic>> _allRecords = [];
  bool _loadingData = true;
  bool _loadingFilters = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchFilters();
    _fetchLeaveBalance();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── FETCH EMPLOYEES AND DEPARTMENTS FROM API ─────────────────────────────
  Future<void> _fetchFilters() async {
    setState(() { _loadingFilters = true; });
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

        // Extract unique employee names and departments
        final Set<String> employeeSet = {};
        final Set<String> departmentSet = {};

        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            final empName = (item['empName'] ??
                item['userName'] ??
                item['UserName'] ??
                item['fullName'] ??
                item['FullName'] ??
                item['name'] ??
                item['Name'] ??
                '').toString().trim();

            final deptName = (item['deptName'] ??
                item['departmentName'] ??
                item['DepartmentName'] ??
                item['department'] ??
                item['dept'] ??
                '').toString().trim();

            if (empName.isNotEmpty) {
              employeeSet.add(empName);
              if (deptName.isNotEmpty) {
                departmentSet.add(deptName);
              }
            }
          }
        }

        final List<String> employees = ['All', ...employeeSet.toList()..sort()];
        final List<String> departments = ['All', ...departmentSet.toList()..sort()];

        debugPrint('✅ Employees loaded: ${employees.length}');
        debugPrint('✅ Departments loaded: ${departments.length}');

        if (mounted) {
          setState(() {
            _employeeOptions = employees;
            _departmentOptions = departments;
            _loadingFilters = false;
          });
        }
      } else {
        throw Exception('Failed to load filters');
      }
    } catch (e) {
      debugPrint('❌ _fetchFilters error: $e');
      if (mounted) {
        setState(() {
          _employeeOptions = ["All", "Bo Polin", "Geuch Hor", "Sok San"];
          _departmentOptions = ["All", "IT Department", "HR Department", "Finance"];
          _loadingFilters = false;
        });
      }
    }
  }

  // ── FETCH LEAVE BALANCE FROM API ─────────────────────────────────────────
  Future<void> _fetchLeaveBalance() async {
    setState(() { _loadingData = true; _error = null; });
    try {
      final token = await AuthService.getToken();
      final headers = {
        'Authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      };

      final response = await http.get(
        Uri.parse('$_baseUrl/api/Leave/GetLeaveBalanceReport?userName=Hengchamnan&year=$selectedYear'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('GetLeaveBalanceReport response: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> raw = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['Data'] ?? decoded['result'] ?? decoded['items'] ?? []);

        debugPrint('📋 Found ${raw.length} leave balance records');

        final List<Map<String, dynamic>> records = [];

        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            final record = _parseBalanceFromJson(item);
            if (record.isNotEmpty) {
              records.add(record);
            }
          }
        }

        if (mounted) {
          setState(() {
            _allRecords = records;
            _loadingData = false;
          });
        }
      } else {
        // Use mock data if API fails
        setState(() {
          _allRecords = _getMockData();
          _loadingData = false;
          _error = 'Using demo data. API connection failed.';
        });
      }
    } catch (e) {
      debugPrint('❌ _fetchLeaveBalance error: $e');
      if (mounted) {
        setState(() {
          _allRecords = _getMockData();
          _loadingData = false;
          _error = 'Using demo data. API connection failed.';
        });
      }
    }
  }

  Map<String, dynamic> _parseBalanceFromJson(Map<String, dynamic> json) {
    return {
      "name": json['empName']?.toString() ??
          json['userName']?.toString() ??
          json['employeeName']?.toString() ??
          'Unknown',
      "position": json['position']?.toString() ??
          json['jobTitle']?.toString() ??
          'Staff',
      "department": json['deptName']?.toString() ??
          json['departmentName']?.toString() ??
          json['department']?.toString() ??
          'N/A',
      "year": json['year']?.toString() ?? selectedYear,
      "anlLimited": _formatNumber(json['annualLeaveLimit']),
      "anlTaken": _formatNumber(json['annualLeaveTaken']),
      "anlPlan": _formatNumber(json['annualLeavePlanned']),
      "anlAvailable": _formatNumber(json['annualLeaveAvailable']),
      "wfhLimited": _formatNumber(json['wfhLimit']),
      "wfhTaken": _formatNumber(json['wfhTaken']),
      "wfhPlan": _formatNumber(json['wfhPlanned']),
      "wfhAvailable": _formatNumber(json['wfhAvailable']),
    };
  }

  String _formatNumber(dynamic value) {
    if (value == null) return '0.00';
    if (value is int) return '${value}.00';
    if (value is double) return value.toStringAsFixed(2);
    return value.toString();
  }

  List<Map<String, dynamic>> _getMockData() {
    return [
      {
        "name": 'Bo Polin',
        "position": 'Software Developer',
        "department": 'IT Department',
        "year": '2026',
        "anlLimited": '5.00', "anlTaken": '0.00', "anlPlan": '1.50', "anlAvailable": '3.50',
        "wfhLimited": '12.00', "wfhTaken": '2.00', "wfhPlan": '1.00', "wfhAvailable": '9.00',
      },
      {
        "name": 'Geuch Hor',
        "position": 'Senior Developer',
        "department": 'IT Department',
        "year": '2026',
        "anlLimited": '5.00', "anlTaken": '1.00', "anlPlan": '0.00', "anlAvailable": '4.00',
        "wfhLimited": '12.00', "wfhTaken": '5.00', "wfhPlan": '0.00', "wfhAvailable": '7.00',
      },
      {
        "name": 'Sok San',
        "position": 'UI/UX Designer',
        "department": 'HR Department',
        "year": '2026',
        "anlLimited": '5.00', "anlTaken": '2.00', "anlPlan": '1.00', "anlAvailable": '2.00',
        "wfhLimited": '12.00', "wfhTaken": '3.00', "wfhPlan": '2.00', "wfhAvailable": '7.00',
      },
      {
        "name": 'Sara Kim',
        "position": 'Project Manager',
        "department": 'Finance',
        "year": '2026',
        "anlLimited": '5.00', "anlTaken": '1.50', "anlPlan": '0.50', "anlAvailable": '3.00',
        "wfhLimited": '12.00', "wfhTaken": '4.00', "wfhPlan": '1.00', "wfhAvailable": '7.00',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase().trim();

    // Filter by search + employee + department + year
    final filtered = _allRecords.where((r) {
      final matchEmployee = selectedEmployee == "All" || r['name'] == selectedEmployee;
      final matchDept = selectedDept == "All" || r['department'] == selectedDept;
      final matchYear = selectedYear == "All" || r['year'] == selectedYear;
      final matchSearch = query.isEmpty ||
          (r['name']?.toString().toLowerCase().contains(query) ?? false) ||
          (r['position']?.toString().toLowerCase().contains(query) ?? false) ||
          (r['department']?.toString().toLowerCase().contains(query) ?? false);
      return matchEmployee && matchDept && matchYear && matchSearch;
    }).toList();

    final int totalPages = filtered.isEmpty ? 1 : (filtered.length / _itemsPerPage).ceil().clamp(1, 999);
    final int startIndex = (_currentPage - 1) * _itemsPerPage;
    final paginatedRecords = filtered.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE BALANCE REPORT',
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
          _buildFilterHub(),

          // Show error banner if exists
          if (_error != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.orange.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: TextStyle(fontSize: 12, color: Colors.orange.shade700),
                    ),
                  ),
                ],
              ),
            ),

          // Scrollable area
          Expanded(
            child: _loadingData
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off_rounded, size: 48, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    query.isNotEmpty
                        ? 'No results for "$query"'
                        : 'No records found',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
                : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: Text("EMPLOYEE RECORDS",
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 1)),
                ),
                ...paginatedRecords.map((data) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _EmployeeCard(
                    name: data['name'],
                    position: data['position'],
                    anlLimited: data['anlLimited'],
                    anlTaken: data['anlTaken'],
                    anlPlan: data['anlPlan'],
                    anlAvailable: data['anlAvailable'],
                    wfhLimited: data['wfhLimited'],
                    wfhTaken: data['wfhTaken'],
                    wfhPlan: data['wfhPlan'],
                    wfhAvailable: data['wfhAvailable'],
                  ),
                )).toList(),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Fixed bottom pagination
          if (filtered.isNotEmpty && !_loadingData)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: borderLight, width: 1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(13),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: PaginationWidget(
                  currentPage: _currentPage,
                  totalPages: totalPages,
                  onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                  onNext: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                  onPageTap: (page) => setState(() => _currentPage = page),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterHub() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderLight),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          _buildAnimatedDropdown(
            label: "EMPLOYEE",
            value: selectedEmployee,
            options: _employeeOptions,
            icon: Icons.person_outline,
            loading: _loadingFilters,
            onSelect: (val) => setState(() {
              selectedEmployee = val;
              _currentPage = 1;
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildAnimatedDropdown(
                  label: "DEPARTMENT",
                  value: selectedDept,
                  options: _departmentOptions,
                  icon: Icons.business_outlined,
                  loading: _loadingFilters,
                  onSelect: (val) => setState(() {
                    selectedDept = val;
                    _currentPage = 1;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAnimatedDropdown(
                  label: "YEAR",
                  value: selectedYear,
                  options: const ["All", "2024", "2025", "2026", "2027"],
                  icon: Icons.calendar_today,
                  onSelect: (val) {
                    setState(() {
                      selectedYear = val;
                      _currentPage = 1;
                    });
                    _fetchLeaveBalance(); // Refetch when year changes
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderLight),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _currentPage = 1),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.blueGrey, size: 18),
          hintText: 'Search by name, position or department...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.close, size: 16, color: Colors.grey),
            onPressed: () => setState(() {
              _searchController.clear();
              _currentPage = 1;
            }),
          )
              : null,
        ),
      ),
    );
  }

  // ── PROFESSIONAL ANIMATED DROPDOWN ────────────────────────────────────────
  Widget _buildAnimatedDropdown({
    required String label,
    required String value,
    required List<String> options,
    required IconData icon,
    required void Function(String) onSelect,
    bool loading = false,
  }) {
    if (loading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 4),
            child: Text(label,
                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5)),
          ),
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderLight),
            ),
            child: const Row(
              children: [
                SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                SizedBox(width: 8),
                Text('Loading...', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      );
    }

    final isActive = value != 'All';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 4),
          child: Text(label,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.blueGrey, letterSpacing: 0.5)),
        ),
        GestureDetector(
          onTap: () => _showDropdownSheet(
            title: label,
            options: options,
            selected: value,
            icon: icon,
            onSelect: onSelect,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isActive ? primaryBlue.withAlpha(10) : surfaceColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isActive ? primaryBlue.withAlpha(102) : borderLight,
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: isActive ? primaryBlue : Colors.grey.shade400),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                      color: isActive ? const Color(0xFF1A1A2E) : Colors.grey.shade600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isActive ? primaryBlue.withAlpha(26) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: isActive ? primaryBlue : Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDropdownSheet({
    required String title,
    required List<String> options,
    required String selected,
    required IconData icon,
    required void Function(String) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String searchQuery = '';

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = options
                .where((item) => item.toLowerCase().contains(searchQuery.toLowerCase()))
                .toList();

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: primaryBlue.withAlpha(26),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(icon, color: primaryBlue, size: 17),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Select $title',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.close_rounded,
                                size: 16, color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Search bar
                  if (options.length > 5)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded,
                                size: 17, color: Colors.grey.shade400),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                onChanged: (q) => setSheetState(() => searchQuery = q),
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'Search...',
                                  hintStyle: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade400),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (searchQuery.isNotEmpty)
                              GestureDetector(
                                onTap: () => setSheetState(() => searchQuery = ''),
                                child: Icon(Icons.close_rounded,
                                    size: 16, color: Colors.grey.shade400),
                              ),
                          ],
                        ),
                      ),
                    ),

                  if (options.length > 5) const SizedBox(height: 10),

                  // Count row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Row(
                      children: [
                        Text(
                          '${filtered.length} result${filtered.length == 1 ? '' : 's'}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (selected != 'All') ...[
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              onSelect('All');
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Clear selection',
                              style: TextStyle(
                                fontSize: 11,
                                color: primaryBlue,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                                decorationColor: primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  Divider(height: 1, color: Colors.grey.shade100),

                  // Items list
                  Flexible(
                    child: filtered.isEmpty
                        ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 36, color: Colors.grey.shade300),
                          const SizedBox(height: 8),
                          Text(
                            'No results found',
                            style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade400),
                          ),
                        ],
                      ),
                    )
                        : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isSelected = item == selected;
                        final initial = item.isNotEmpty ? item[0].toUpperCase() : '?';

                        return InkWell(
                          onTap: () {
                            onSelect(item);
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? primaryBlue.withAlpha(15) : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(color: primaryBlue.withAlpha(64))
                                  : null,
                            ),
                            child: Row(
                              children: [
                                // Avatar with initial
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryBlue.withAlpha(38)
                                        : Colors.grey.shade100,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? primaryBlue.withAlpha(76)
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      initial,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? primaryBlue : Colors.grey.shade500,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Item name
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      color: isSelected ? primaryBlue : const Color(0xFF2D2D2D),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                                // Check indicator
                                if (isSelected)
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: primaryBlue,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    ),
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
}

class _EmployeeCard extends StatelessWidget {
  final String name, position, anlLimited, anlTaken, anlPlan, anlAvailable,
      wfhLimited, wfhTaken, wfhPlan, wfhAvailable;

  const _EmployeeCard({
    required this.name, required this.position,
    required this.anlLimited, required this.anlTaken,
    required this.anlPlan, required this.anlAvailable,
    required this.wfhLimited, required this.wfhTaken,
    required this.wfhPlan, required this.wfhAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF0EA5E9).withAlpha(26),
                  child: Text(name.isNotEmpty ? name[0] : '?',
                      style: const TextStyle(color: Color(0xFF0EA5E9), fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      Text(position, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildTableHeader(),
          _buildRow("Limited", anlLimited, wfhLimited, false),
          _buildRow("Taken", anlTaken, wfhTaken, false),
          _buildRow("Plan", anlPlan, wfhPlan, false),
          const Divider(height: 1, thickness: 0.5, indent: 20, endIndent: 20),
          _buildRow("Available", anlAvailable, wfhAvailable, true),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
      child: const Row(
        children: [
          Expanded(flex: 2, child: Text("DETAILS",
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.blueGrey))),
          Expanded(child: Center(child: Text("ANL",
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF0EA5E9))))),
          Expanded(child: Center(child: Text("WFH",
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF0EA5E9))))),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String anl, String wfh, bool isTotal) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(
              fontSize: 12,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w600,
              color: isTotal ? const Color(0xFF0EA5E9) : Colors.black87,
            )),
          ),
          Expanded(child: Center(child: Text(anl, style: TextStyle(
            fontSize: 12,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
            color: isTotal ? Colors.black : Colors.black54,
          )))),
          Expanded(child: Center(child: Text(wfh, style: TextStyle(
            fontSize: 12,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
            color: isTotal ? Colors.black : Colors.black54,
          )))),
        ],
      ),
    );
  }
}