import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';
import '../../leave_decision/review_leave_decision/views/review_leave_decision_screen.dart';



class LeaveStatusPage extends StatefulWidget {
  const LeaveStatusPage({super.key});

  @override
  State<LeaveStatusPage> createState() => _LeaveStatusPageState();
}

class _LeaveStatusPageState extends State<LeaveStatusPage> {
  int _currentPage = 1;
  final int _itemsPerPage = 3;

  String selectedEmployee   = 'All';
  String selectedDepartment = 'All';
  String selectedStatus     = 'All';
  String selectedMonth      = 'All';
  String selectedYear       = 'All';
  String searchQuery        = '';

  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  List<String> _employeeOptions   = ['All'];
  List<String> _departmentOptions = ['All'];
  bool _loadingMeta = true;
  String? _metaError;

  Future<void> _fetchMeta() async {
    setState(() { _loadingMeta = true; _metaError = null; });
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

      if (!mounted) return;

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

        setState(() {
          _employeeOptions   = ['All', ...employeeSet.toList()..sort()];
          _departmentOptions = ['All', ...departmentSet.toList()..sort()];
          _loadingMeta = false;
        });
      } else {
        _setFallbackMeta();
      }
    } catch (_) {
      if (mounted) _setFallbackMeta();
    }
  }

  void _setFallbackMeta() {
    setState(() {
      _metaError = 'Failed to load filters. Tap retry.';
      _loadingMeta = false;
      _employeeOptions   = ['All', 'Bo Polin', 'Peper Emphrant', 'Gog Rinwit', 'Sara Kim', 'James Lee'];
      _departmentOptions = ['All', 'IT', 'HR', 'Sales', 'Marketing', 'Finance'];
    });
  }

  static const _teal      = Color(0xFF00897B);
  static const _tealLight = Color(0xFFE0F2F1);
  static const _surface   = Colors.white;
  static const _border    = Color(0xFFE5E9EF);
  static const _text1     = Color(0xFF1A2530);
  static const _text2     = Color(0xFF5C6B78);
  static const _text3     = Color(0xFF9EADB7);
  static const _green     = Color(0xFF2E7D32);
  static const _greenBg   = Color(0xFFE8F5E9);
  static const _orange    = Color(0xFFF57C00);
  static const _orangeBg  = Color(0xFFFFF3E0);
  static const _red       = Color(0xFFC62828);
  static const _redBg     = Color(0xFFFFEBEE);
  static const _accent    = Color(0xFF0EA5E9);
  static const _blue      = Color(0xFF29ABE2);
  static const _blueBg    = Color(0xFFEEF6FF);

  final List<_LeaveRecord> _leaveRecords = [
    _LeaveRecord(id: 'LV001', employee: 'Bo Polin',       department: 'IT',
        type: 'Sick Leave',      status: 'Approved',
        requestDate: DateTime(2026, 5, 8),
        startDate:   DateTime(2026, 5, 10), endDate: DateTime(2026, 5, 12),
        reason: 'Medical checkup',
        remarks: 'Approved by HR manager after reviewing medical certificate.'),
    _LeaveRecord(id: 'LV002', employee: 'Peper Emphrant', department: 'HR',
        type: 'Annual Leave',    status: 'Pending',
        requestDate: DateTime(2026, 5, 12),
        startDate:   DateTime(2026, 5, 15), endDate: DateTime(2026, 5, 17),
        reason: 'Family vacation', remarks: ''),
    _LeaveRecord(id: 'LV003', employee: 'Gog Rinwit',     department: 'Sales',
        type: 'Emergency Leave', status: 'Rejected',
        requestDate: DateTime(2026, 5, 3),
        startDate:   DateTime(2026, 5, 5),  endDate: DateTime(2026, 5, 7),
        reason: 'Personal emergency',
        remarks: 'Rejected due to critical project deadline.'),
    _LeaveRecord(id: 'LV004', employee: 'Sara Kim',       department: 'Marketing',
        type: 'Maternity Leave', status: 'Approved',
        requestDate: DateTime(2026, 5, 20),
        startDate:   DateTime(2026, 6, 1),  endDate: DateTime(2026, 8, 31),
        reason: 'Maternity leave',
        remarks: 'Approved as per company maternity policy.'),
    _LeaveRecord(id: 'LV005', employee: 'James Lee',      department: 'Finance',
        type: 'Study Leave',     status: 'Pending',
        requestDate: DateTime(2026, 7, 1),
        startDate:   DateTime(2026, 7, 10), endDate: DateTime(2026, 7, 24),
        reason: 'Certification exam', remarks: ''),
  ];

  // FIX: Convert _LeaveRecord → both LeaveRequest and Map for LeaveReviewPage
  LeaveRequest _recordToLeaveRequest(_LeaveRecord r) => LeaveRequest(
    id:             r.id,
    employee:       r.employee,
    department:     r.department,
    requestDate:    _fmtFull(r.requestDate),
    leaveType:      r.type,
    daysTaken:      '${r.endDate.difference(r.startDate).inDays + 1} Day(s)',
    leaveDate:      '${_fmtFull(r.startDate)} – ${_fmtFull(r.endDate)}',
    reason:         r.reason,
    remarks:        r.remarks,
    approvalStatus: r.status, penalty: '', approvedDate: '', leaveRange: '', leavePeriod: '', status: '', position: '', empName: '',
  );

  Map<String, dynamic> _recordToMap(_LeaveRecord r) => {
    'id':          r.id,
    'name':        r.employee,
    'role':        r.department,
    'requestDate': _fmtFull(r.requestDate),
    'leaveType':   r.type,
    'leavePeriod': '${r.endDate.difference(r.startDate).inDays + 1} Day(s)',
    'leaveRange':  '${_fmtFull(r.startDate)} – ${_fmtFull(r.endDate)}',
    'reason':      r.reason,
    'remarks':     r.remarks,
    'status':      r.status,
    'penalty':     '0',
    'approvedDate': r.status == 'Approved' ? _fmtFull(r.endDate) : '—',
  };

  List<_LeaveRecord> get _allFilteredRecords => _leaveRecords.where((r) {
    final q = searchQuery.toLowerCase();
    return (selectedEmployee   == 'All' || r.employee   == selectedEmployee)
        && (selectedDepartment == 'All' || r.department == selectedDepartment)
        && (selectedStatus     == 'All' || r.status     == selectedStatus)
        && (selectedMonth      == 'All' || _abbr(r.startDate.month) == selectedMonth)
        && (selectedYear       == 'All' || r.startDate.year.toString() == selectedYear)
        && (q.isEmpty
            || r.employee.toLowerCase().contains(q)
            || r.department.toLowerCase().contains(q)
            || r.reason.toLowerCase().contains(q)
            || r.id.toLowerCase().contains(q));
  }).toList();

  List<_LeaveRecord> get _currentPageRecords {
    final all = _allFilteredRecords;
    final s   = (_currentPage - 1) * _itemsPerPage;
    if (s >= all.length) return [];
    return all.sublist(s, (s + _itemsPerPage).clamp(0, all.length));
  }

  @override
  void initState() {
    super.initState();
    _fetchMeta();
  }

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text('LEAVE STATUS REPORT',
            style: TextStyle(color: Colors.white, fontSize: 16,
                fontWeight: FontWeight.w600, letterSpacing: 0.5)),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ],
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: _buildFiltersSection(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _buildSectionHeader(),
                const SizedBox(height: 14),
                _buildLeaveRecordsList(),
              ]),
            ),
          ),
          _buildPaginationSection(),
        ],
      ),
    );
  }

  Widget _buildPaginationSection() {
    final totalPages = (_allFilteredRecords.length / _itemsPerPage).ceil();
    if (totalPages <= 1) return const SizedBox.shrink();
    return PaginationWidget(
      currentPage: _currentPage,
      totalPages: totalPages,
      onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
      onNext: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
      onPageTap: (p) => setState(() => _currentPage = p),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 16,
            offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
                color: _tealLight, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.tune_rounded, size: 16, color: _teal),
          ),
          const SizedBox(width: 10),
          const Text('Filter & Search',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _text1)),
          const Spacer(),
          _buildResetButton(),
        ]),
        const SizedBox(height: 16),
        _buildSearchField(),
        const SizedBox(height: 16),
        const Divider(color: _border, height: 1),
        const SizedBox(height: 16),

        if (_metaError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              const Icon(Icons.warning_amber_rounded, size: 14, color: _orange),
              const SizedBox(width: 6),
              Text(_metaError!, style: const TextStyle(fontSize: 12, color: _orange)),
              const Spacer(),
              GestureDetector(
                onTap: _fetchMeta,
                child: const Text('Retry',
                    style: TextStyle(fontSize: 12, color: _accent,
                        fontWeight: FontWeight.w700)),
              ),
            ]),
          ),

        Row(children: [
          Expanded(child: _labeledDropdown(
            label: 'Employee', icon: Icons.person_outline,
            value: selectedEmployee, options: _employeeOptions, loading: _loadingMeta,
            onSelect: (v) => setState(() { selectedEmployee = v; _currentPage = 1; }),
          )),
          const SizedBox(width: 12),
          Expanded(child: _labeledDropdown(
            label: 'Department', icon: Icons.business,
            value: selectedDepartment, options: _departmentOptions, loading: _loadingMeta,
            onSelect: (v) => setState(() { selectedDepartment = v; _currentPage = 1; }),
          )),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _labeledDropdown(
            label: 'Status', icon: Icons.flag_outlined,
            value: selectedStatus,
            options: const ['All', 'Pending', 'Approved', 'Rejected'],
            onSelect: (v) => setState(() { selectedStatus = v; _currentPage = 1; }),
          )),
          const SizedBox(width: 12),
          Expanded(child: _labeledDropdown(
            label: 'Month', icon: Icons.calendar_today,
            value: selectedMonth,
            options: const ['All','Jan','Feb','Mar','Apr','May','Jun',
              'Jul','Aug','Sep','Oct','Nov','Dec'],
            onSelect: (v) => setState(() { selectedMonth = v; _currentPage = 1; }),
          )),
        ]),
        const SizedBox(height: 12),
        _labeledDropdown(
          label: 'Year', icon: Icons.history,
          value: selectedYear, options: const ['All', '2024', '2025', '2026'],
          fullWidth: true,
          onSelect: (v) => setState(() { selectedYear = v; _currentPage = 1; }),
        ),
      ]),
    );
  }

  Widget _labeledDropdown({
    required String label, required IconData icon,
    required String value, required List<String> options,
    bool loading = false, bool fullWidth = false,
    required void Function(String) onSelect,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Label(label),
      const SizedBox(height: 5),
      loading
          ? _shimmerDropdown()
          : _buildAnimatedDropdown(
        value: value, options: options, icon: icon,
        activeColor: _accent, fullWidth: fullWidth, onSelect: onSelect,
      ),
    ]);
  }

  Widget _buildAnimatedDropdown({
    required String value, required List<String> options,
    required IconData icon, required Color activeColor,
    required void Function(String) onSelect, bool fullWidth = false,
  }) {
    final isActive = value != 'All';
    return GestureDetector(
      onTap: () => _showDropdownSheet(
        title: '', options: options, selected: value,
        icon: icon, activeColor: activeColor, onSelect: onSelect,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: fullWidth ? double.infinity : null,
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withAlpha(10) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? activeColor.withAlpha(102) : Colors.grey.shade200,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isActive ? activeColor : Colors.grey.shade400),
            const SizedBox(width: 8),
            Expanded(
              child: Text(value,
                  style: TextStyle(fontSize: 13,
                      fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                      color: isActive ? const Color(0xFF1A1A2E) : Colors.grey.shade400),
                  overflow: TextOverflow.ellipsis),
            ),
            Container(
              width: 26, height: 26,
              decoration: BoxDecoration(
                color: isActive ? activeColor.withAlpha(26) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(Icons.keyboard_arrow_down_rounded, size: 18,
                  color: isActive ? activeColor : Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  void _showDropdownSheet({
    required String title, required List<String> options,
    required String selected, required IconData icon,
    required Color activeColor, required void Function(String) onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String sheetSearch = '';
        return StatefulBuilder(builder: (context, setSheetState) {
          final filtered = options
              .where((item) => item.toLowerCase().contains(sheetSearch.toLowerCase()))
              .toList();
          return Container(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75),
            decoration: const BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Container(width: 40, height: 4,
                      decoration: BoxDecoration(color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2)))),
              Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(children: [
                    Container(width: 32, height: 32,
                        decoration: BoxDecoration(color: activeColor.withAlpha(26),
                            borderRadius: BorderRadius.circular(8)),
                        child: Icon(icon, color: activeColor, size: 17)),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Select $title',
                        style: const TextStyle(fontSize: 15,
                            fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)))),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(width: 30, height: 30,
                          decoration: BoxDecoration(color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8)),
                          child: Icon(Icons.close_rounded, size: 16,
                              color: Colors.grey.shade600)),
                    ),
                  ])),
              const SizedBox(height: 14),
              if (options.length > 5) ...[
                Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200)),
                      child: Row(children: [
                        Icon(Icons.search_rounded, size: 17, color: Colors.grey.shade400),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(
                          onChanged: (q) => setSheetState(() => sheetSearch = q),
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                              hintText: 'Search...',
                              hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                              border: InputBorder.none, isDense: true),
                        )),
                        if (sheetSearch.isNotEmpty)
                          GestureDetector(
                            onTap: () => setSheetState(() => sheetSearch = ''),
                            child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade400),
                          ),
                      ])),
                ),
                const SizedBox(height: 10),
              ],
              Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Row(children: [
                    Text('${filtered.length} result${filtered.length == 1 ? '' : 's'}',
                        style: TextStyle(fontSize: 11,
                            color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                    if (selected != 'All') ...[
                      const Spacer(),
                      GestureDetector(
                        onTap: () { onSelect('All'); Navigator.pop(context); },
                        child: Text('Clear selection',
                            style: TextStyle(fontSize: 11, color: activeColor,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                                decorationColor: activeColor)),
                      ),
                    ],
                  ])),
              Divider(height: 1, color: Colors.grey.shade100),
              Flexible(child: filtered.isEmpty
                  ? Padding(padding: const EdgeInsets.all(32),
                  child: Column(children: [
                    Icon(Icons.search_off_rounded, size: 36, color: Colors.grey.shade300),
                    const SizedBox(height: 8),
                    Text('No results found',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                  ]))
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item       = filtered[index];
                  final isSelected = item == selected;
                  final initial    = item.isNotEmpty ? item[0].toUpperCase() : '?';
                  return InkWell(
                    onTap: () { onSelect(item); Navigator.pop(context); },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? activeColor.withAlpha(15) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isSelected ? Border.all(color: activeColor.withAlpha(64)) : null,
                      ),
                      child: Row(children: [
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(
                              color: isSelected ? activeColor.withAlpha(38) : Colors.grey.shade100,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: isSelected ? activeColor.withAlpha(76) : Colors.grey.shade200)),
                          child: Center(child: Text(initial,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold,
                                  color: isSelected ? activeColor : Colors.grey.shade500))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(item,
                            style: TextStyle(fontSize: 13.5,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: isSelected ? activeColor : const Color(0xFF2D2D2D)),
                            overflow: TextOverflow.ellipsis)),
                        if (isSelected)
                          Container(
                              width: 22, height: 22,
                              decoration: BoxDecoration(color: activeColor, shape: BoxShape.circle),
                              child: const Icon(Icons.check_rounded, size: 13, color: Colors.white)),
                      ]),
                    ),
                  );
                },
              )),
              SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
            ]),
          );
        });
      },
    );
  }

  Widget _shimmerDropdown() {
    return Container(
      height: 46, padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: const Color(0xFFF4F6F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _border)),
      child: Row(children: [
        Container(width: 15, height: 15,
            decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 8),
        Container(width: 72, height: 10,
            decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(4))),
        const Spacer(),
        const SizedBox(width: 14, height: 14,
            child: CircularProgressIndicator(strokeWidth: 1.5, color: Color(0xFFD0D5DD))),
      ]),
    );
  }

  Widget _buildSearchField() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _Label('Search Records'),
      const SizedBox(height: 5),
      TextField(
        onChanged: (v) => setState(() { searchQuery = v; _currentPage = 1; }),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Search ID, name, or department...',
          hintStyle: const TextStyle(fontSize: 13, color: _text3),
          prefixIcon: const Icon(Icons.search, size: 18, color: _text3),
          fillColor: const Color(0xFFF4F6F9),
          filled: true,
          contentPadding: const EdgeInsets.all(10),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
        ),
        style: const TextStyle(fontSize: 13),
      ),
    ]);
  }

  Widget _buildResetButton() {
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: _red, backgroundColor: _redBg,
          padding: const EdgeInsets.symmetric(horizontal: 10)),
      onPressed: () => setState(() {
        _currentPage      = 1;
        selectedEmployee  = 'All'; selectedDepartment = 'All';
        selectedStatus    = 'All'; selectedMonth      = 'All';
        selectedYear      = 'All'; searchQuery        = '';
      }),
      icon: const Icon(Icons.refresh, size: 14),
      label: const Text('Reset', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSectionHeader() {
    return Text('Leave Records (${_allFilteredRecords.length})',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _text1));
  }

  Widget _buildLeaveRecordsList() {
    final records = _currentPageRecords;
    if (records.isEmpty) {
      return const Center(child: Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text('No records found.')));
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: records.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final globalIndex = (_currentPage - 1) * _itemsPerPage + i + 1;
        return _buildLeaveCard(records[i], globalIndex);
      },
    );
  }

  Widget _buildLeaveCard(_LeaveRecord record, int rowNumber) {
    final style = _statusStyle(record.status);
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(
            color: Colors.black.withAlpha(8), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: IntrinsicHeight(
        child: Row(children: [
          Container(
            width: 4,
            decoration: BoxDecoration(
              color: style.accent,
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    Text('#$rowNumber',
                        style: const TextStyle(fontSize: 11, color: _text3, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: _blueBg, borderRadius: BorderRadius.circular(6)),
                      child: Text(record.id,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _blue)),
                    ),
                  ]),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(8)),
                    child: Text(record.status,
                        style: TextStyle(color: style.accent, fontWeight: FontWeight.bold, fontSize: 10)),
                  ),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.person_outline, size: 13, color: _text3),
                  const SizedBox(width: 5),
                  Text(record.employee,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _text1)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: _tealLight, borderRadius: BorderRadius.circular(5)),
                    child: Text(record.department,
                        style: const TextStyle(fontSize: 10, color: _teal, fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 6),
                _cardInfoRow(Icons.calendar_today_outlined, 'Request Date', _fmtFull(record.requestDate)),
                const SizedBox(height: 4),
                _cardInfoRow(Icons.date_range_outlined, 'Leave Period',
                    '${_fmtFull(record.startDate)} – ${_fmtFull(record.endDate)}'),
                const SizedBox(height: 4),
                _cardInfoRow(Icons.category_outlined, 'Leave Type', record.type),
                const SizedBox(height: 4),
                _cardInfoRow(Icons.notes_outlined, 'Reason', record.reason),
                if (record.remarks.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _cardInfoRow(Icons.comment_outlined, 'Remarks', record.remarks),
                ],
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: ElevatedButton(
                        onPressed: () => _showDetailSheet(record),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _blue, elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Detail',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // FIX: pass both leave: and item: correctly
                  _squareIconButton(
                    icon: Icons.info,
                    color: const Color(0xFF0284C7),
                    borderColor: const Color(0xFFBAE6FD),
                    bgColor: const Color(0xFFF0F9FF),
                    onTap: () async {
                      final result = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LeaveReviewPage(
                            leave: _recordToLeaveRequest(record),
                            item:  _recordToMap(record),
                          ),
                        ),
                      );
                      if (result == true && mounted) setState(() {});
                    },
                  ),
                  const SizedBox(width: 8),
                  _squareIconButton(
                    icon: Icons.delete_outline_rounded,
                    color: _red,
                    borderColor: const Color(0xFFFECACA),
                    bgColor: const Color(0xFFFFF5F5),
                    onTap: () => _confirmDelete(record),
                  ),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _squareIconButton({
    required IconData icon, required Color color,
    required Color borderColor, required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: bgColor, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  Widget _cardInfoRow(IconData icon, String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 13, color: _text3),
      const SizedBox(width: 5),
      Text('$label: ', style: const TextStyle(fontSize: 11, color: _text3)),
      Expanded(child: Text(value,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _text2),
          overflow: TextOverflow.ellipsis)),
    ]);
  }

  void _confirmDelete(_LeaveRecord record) {
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: _redBg, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.delete_outline_rounded, color: _red, size: 22),
          ),
          const SizedBox(width: 12),
          const Text('Delete Record', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ]),
        content: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 13, color: _text3, height: 1.5),
            children: [
              const TextSpan(text: 'Are you sure you want to delete leave request '),
              TextSpan(text: record.id,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: _blue)),
              const TextSpan(text: ' for '),
              TextSpan(text: record.employee,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: _text1)),
              const TextSpan(text: '?\n\nThis action cannot be undone.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Cancel', style: TextStyle(color: _text3)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              setState(() => _leaveRecords.remove(record));
              final totalPages = (_allFilteredRecords.length / _itemsPerPage).ceil();
              if (_currentPage > totalPages && totalPages > 0) {
                setState(() => _currentPage = totalPages);
              }
              Navigator.pop(dCtx);
              _showSnack('Leave record ${record.id} deleted.', isError: false);
            },
            icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.white),
            label: const Text('Delete',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
                backgroundColor: _red, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          ),
        ],
      ),
    );
  }

  void _showDetailSheet(_LeaveRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final style     = _statusStyle(record.status);
          final isPending = record.status == 'Pending';

          void changeStatus(String newStatus) {
            final isApprove = newStatus == 'Approved';
            showDialog(
              context: ctx,
              builder: (dCtx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Row(children: [
                  Icon(isApprove ? Icons.check_circle_outline : Icons.cancel_outlined,
                      color: isApprove ? _green : _red, size: 22),
                  const SizedBox(width: 8),
                  Text('${isApprove ? "Approve" : "Reject"} Request',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ]),
                content: Text(
                  'Are you sure you want to ${isApprove ? "approve" : "reject"} '
                      'leave request ${record.id} for ${record.employee}?',
                  style: const TextStyle(fontSize: 13, color: _text3),
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dCtx),
                      child: const Text('Cancel', style: TextStyle(color: _text3))),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => record.status = newStatus);
                      setSheet(() {});
                      Navigator.pop(dCtx);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: isApprove ? _green : _red, elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: Text(isApprove ? 'Approve' : 'Reject',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }

          return Container(
            decoration: const BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2))),
              Row(children: [
                Container(width: 46, height: 46,
                    decoration: BoxDecoration(color: _tealLight, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.event_note_outlined, color: _teal, size: 22)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(record.employee,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _text1)),
                  const SizedBox(height: 2),
                  Row(children: [
                    Text(record.id,
                        style: const TextStyle(fontSize: 12, color: _blue, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: _tealLight, borderRadius: BorderRadius.circular(5)),
                      child: Text(record.department,
                          style: const TextStyle(fontSize: 10, color: _teal, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: style.bg, borderRadius: BorderRadius.circular(8)),
                  child: Text(record.status,
                      style: TextStyle(color: style.accent, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFD),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border)),
                child: Column(children: [
                  Row(children: [
                    Expanded(child: _detailCell(Icons.calendar_today_outlined,
                        'Request Date', _fmtFull(record.requestDate))),
                    const SizedBox(width: 12),
                    Expanded(child: _detailCell(Icons.category_outlined, 'Leave Type', record.type)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _detailCell(Icons.play_arrow_outlined,
                        'Start Date', _fmtFull(record.startDate))),
                    const SizedBox(width: 12),
                    Expanded(child: _detailCell(Icons.stop_outlined,
                        'End Date', _fmtFull(record.endDate))),
                  ]),
                ]),
              ),
              const SizedBox(height: 12),
              _detailFullCard(Icons.notes_outlined, 'Reason', record.reason),
              const SizedBox(height: 12),
              _detailFullCard(Icons.comment_outlined, 'Remarks',
                  record.remarks.isNotEmpty ? record.remarks : 'No remarks yet.'),
              const SizedBox(height: 20),
              if (isPending) ...[
                Row(children: [
                  Expanded(child: SizedBox(height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => changeStatus('Rejected'),
                      icon: const Icon(Icons.close, size: 16, color: Colors.white),
                      label: const Text('Reject',
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(backgroundColor: _red, elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: SizedBox(height: 44,
                    child: ElevatedButton.icon(
                      onPressed: () => changeStatus('Approved'),
                      icon: const Icon(Icons.check, size: 16, color: Colors.white),
                      label: const Text('Approve',
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(backgroundColor: _green, elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  )),
                ]),
                const SizedBox(height: 10),
              ],
              SizedBox(
                width: double.infinity, height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPending ? Colors.white : _blue, elevation: 0,
                    side: isPending ? const BorderSide(color: _border) : BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Close',
                      style: TextStyle(
                          color: isPending ? _text3 : Colors.white,
                          fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          );
        },
      ),
    );
  }

  Widget _detailCell(IconData icon, String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 13, color: _text3),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: _text3, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 4),
      Text(value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _text1),
          overflow: TextOverflow.ellipsis),
    ]);
  }

  Widget _detailFullCard(IconData icon, String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFF8FAFD),
          borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 13, color: _text3),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11, color: _text3, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _text1)),
      ]),
    );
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

  _StatusStyle _statusStyle(String s) {
    if (s == 'Approved') return _StatusStyle(_green, _greenBg);
    if (s == 'Rejected') return _StatusStyle(_red, _redBg);
    return _StatusStyle(_orange, _orangeBg);
  }

  String _fmtFull(DateTime d) => '${d.day} ${_abbr(d.month)} ${d.year}';
  String _abbr(int m) => ['Jan','Feb','Mar','Apr','May','Jun',
    'Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF9EADB7)));
}

class _LeaveRecord {
  _LeaveRecord({
    required this.id, required this.employee, required this.department,
    required this.type, required this.status,
    required this.requestDate, required this.startDate, required this.endDate,
    required this.reason, this.remarks = '',
  });
  final String id;
  final String employee;
  final String department;
  String type;
  String status;
  String reason;
  String remarks;
  final DateTime requestDate, startDate, endDate;
}

class _StatusStyle {
  const _StatusStyle(this.accent, this.bg);
  final Color accent, bg;
}