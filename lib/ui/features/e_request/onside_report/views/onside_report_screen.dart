import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../home/views/home_screen.dart';
import '../onsite_review/views/onsite_review_screen.dart';


class OnsideReportPage extends StatefulWidget {
  const OnsideReportPage({super.key});

  @override
  State<OnsideReportPage> createState() => _OnsideReportPageState();
}


class _OnsideReportPageState extends State<OnsideReportPage> {
  static const Color _primary  = Color(0xFF29ABE2);
  static const Color _surface  = Color(0xFFF8FAFD);
  static const Color _border   = Color(0xFFE4EAF2);
  static const Color _textDark = Color(0xFF1E2A3B);
  static const Color _textMuted= Color(0xFF8C97A8);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  int _currentPage = 1;
  final int _itemsPerPage = 4;

  String? selectedEmployee = 'All';
  String? selectedStatus   = 'All';
  String? selectedYear     = 'All';
  String? selectedMonth    = 'All';

  bool _isLoading          = false;
  bool _isLoadingEmployees = false;
  String? _errorMessage;

  List<OnsideSupportRecord> _allRecords     = [];
  List<String>              _employeeOptions = ['All'];

  static const List<String> _monthNames = [
    'All','January','February','March','April','May','June',
    'July','August','September','October','November','December',
  ];

  List<String> get _yearOptions {
    final y = DateTime.now().year;
    return ['All', ...List.generate(5, (i) => (y - i).toString())];
  }

  String _extractYear (String date) => date.length >= 4 ? date.substring(0, 4)    : '';
  String _extractMonth(String date) => date.length >= 7 ? date.substring(5, 7)    : '';

  // ── Fetch employees ──────────────────────────────────────────
  Future<void> _fetchEmployees() async {
    setState(() => _isLoadingEmployees = true);
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/api/Master/User/GetAllEmployees?username=eadmin'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> list = [];
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map) {
          list = decoded['data'] ?? decoded['result'] ?? decoded['records'] ??
              decoded['items'] ?? decoded['employees'] ?? [];
        }
        final names = list.map<String>((e) {
          final m = e as Map<String, dynamic>;
          return (m['empName'] ?? m['EmpName'] ?? m['fullName'] ??
              m['FullName'] ?? m['employeeName'] ?? m['name'] ??
              m['Name'] ?? m['userName'] ?? '').toString().trim();
        }).where((n) => n.isNotEmpty).toSet().toList()..sort();
        if (mounted) setState(() => _employeeOptions = ['All', ...names]);
      }
    } catch (e) {
      debugPrint('❌ GetAllEmployees error: $e');
    } finally {
      if (mounted) setState(() => _isLoadingEmployees = false);
    }
  }

  // ── Fetch records ────────────────────────────────────────────
  Future<void> _fetchRecords() async {
    setState(() { _isLoading = true; _errorMessage = null; });
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/api/OnsideSupport/GetOnsideSupportReport'
            '?onsideId=All&year=2026&userName=All&empName=All'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> dataList = [];
        if (decoded is List) {
          dataList = decoded;
        } else if (decoded is Map) {
          dataList = decoded['data'] ?? decoded['result'] ??
              decoded['records'] ?? decoded['items'] ?? [];
        }
        if (mounted) {
          setState(() {
            _allRecords = dataList
                .map((e) => OnsideSupportRecord.fromJson(e as Map<String, dynamic>))
                .toList();
            _currentPage = 1;
          });
        }
      } else {
        if (mounted) setState(() => _errorMessage = 'Not Found');
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
      if (mounted) setState(() => _errorMessage = 'Connection failed. Please check your network.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
    _fetchRecords();
  }

  // ── Filtered / paged getters ─────────────────────────────────
  List<OnsideSupportRecord> get _filteredRecords {
    return _allRecords.where((r) {
      if (selectedEmployee != 'All' && selectedEmployee != null) {
        if (r.employeeName.trim().toLowerCase() !=
            selectedEmployee!.trim().toLowerCase()) return false;
      }
      if (selectedStatus != 'All' && r.status != selectedStatus) return false;
      if (selectedYear  != 'All' && selectedYear  != null) {
        if (_extractYear(r.requestDate) != selectedYear) return false;
      }
      if (selectedMonth != 'All' && selectedMonth != null) {
        final monthIndex = _monthNames.indexOf(selectedMonth!);
        if (_extractMonth(r.requestDate) != monthIndex.toString().padLeft(2, '0')) return false;
      }
      return true;
    }).toList();
  }

  List<OnsideSupportRecord> get _pagedRecords {
    final list  = _filteredRecords;
    final start = (_currentPage - 1) * _itemsPerPage;
    final end   = start + _itemsPerPage;
    if (start >= list.length) return [];
    return list.sublist(start, end > list.length ? list.length : end);
  }

  int get _activeFilterCount {
    int c = 0;
    if (selectedEmployee != 'All') c++;
    if (selectedStatus   != 'All') c++;
    if (selectedYear     != 'All') c++;
    if (selectedMonth    != 'All') c++;
    return c;
  }

  void _clearAllFilters() => setState(() {
    selectedEmployee = 'All';
    selectedStatus   = 'All';
    selectedYear     = 'All';
    selectedMonth    = 'All';
    _currentPage     = 1;
  });

  void _applyLocalFilter(VoidCallback update) => setState(() {
    update();
    _currentPage = 1;
  });

  // ── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final displayRecords = _pagedRecords;
    final totalPages = (_filteredRecords.length / _itemsPerPage).ceil().clamp(1, 9999);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: _primary,
      appBar: AppBar(
        backgroundColor: _primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              MainTabController.of(context)?.switchTab(0);
            }
          },
        ),
        title: const Text(
          'ONSIDE SUPPORT REPORT',
          style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
            onPressed: () => MainTabController.of(context)?.switchTab(0),
          ),
        ],
      ),
      body: SafeArea(
        top: true, bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft:  Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _buildFilterCard(),
                ),
                if (_activeFilterCount > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: _buildActiveFilterRow(),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: _buildResultCountRow(),
                ),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _border),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator(color: _primary))
                              : _errorMessage != null
                              ? _buildErrorState()
                              : displayRecords.isEmpty
                              ? _buildEmptyState()
                              : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: displayRecords.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (_, i) => _buildSupportCard(displayRecords[i]),
                          ),
                        ),
                        if (!_isLoading && _filteredRecords.length > _itemsPerPage)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: const BoxDecoration(
                              border: Border(top: BorderSide(color: _border)),
                            ),
                            child: PaginationWidget(
                              currentPage: _currentPage,
                              totalPages:  totalPages,
                              onPrev: _currentPage > 1
                                  ? () => setState(() => _currentPage--)
                                  : null,
                              onNext: _currentPage < totalPages
                                  ? () => setState(() => _currentPage++)
                                  : null,
                              onPageTap: (p) => setState(() => _currentPage = p),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Filter widgets ───────────────────────────────────────────
  Widget _buildResultCountRow() {
    final total = _filteredRecords.length;
    return Row(
      children: [
        const Icon(Icons.list_alt_rounded, size: 14, color: _textMuted),
        const SizedBox(width: 6),
        Text(
          '$total result${total == 1 ? '' : 's'} found',
          style: const TextStyle(fontSize: 12, color: _textMuted, fontWeight: FontWeight.w500),
        ),
        if (_activeFilterCount > 0) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: _primary.withAlpha(31),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$_activeFilterCount filter${_activeFilterCount > 1 ? 's' : ''} active',
              style: const TextStyle(fontSize: 10, color: _primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActiveFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Text('Filtering by: ',
              style: TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w500)),
          const SizedBox(width: 4),
          if (selectedEmployee != 'All') ...[
            _filterChip(Icons.person_outline, selectedEmployee!,
                    () => _applyLocalFilter(() => selectedEmployee = 'All')),
            const SizedBox(width: 6),
          ],
          if (selectedStatus != 'All') ...[
            _filterChip(Icons.flag_outlined, selectedStatus!,
                    () => _applyLocalFilter(() => selectedStatus = 'All'),
                color: _statusColor(selectedStatus!)),
            const SizedBox(width: 6),
          ],
          if (selectedYear != 'All') ...[
            _filterChip(Icons.calendar_today_outlined, selectedYear!,
                    () => _applyLocalFilter(() => selectedYear = 'All')),
            const SizedBox(width: 6),
          ],
          if (selectedMonth != 'All') ...[
            _filterChip(Icons.date_range_outlined, selectedMonth!,
                    () => _applyLocalFilter(() => selectedMonth = 'All')),
            const SizedBox(width: 6),
          ],
          GestureDetector(
            onTap: _clearAllFilters,
            child: const Text('Clear all',
                style: TextStyle(
                  fontSize: 11, color: _primary, fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline, decorationColor: _primary,
                )),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(IconData icon, String label, VoidCallback onRemove, {Color color = _primary}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close_rounded, size: 13, color: color),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Approved': return const Color(0xFF22C55E);
      case 'Rejected': return const Color(0xFFEF4444);
      default:         return const Color(0xFFF59E0B);
    }
  }

  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: _primary.withAlpha(26), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.tune_rounded, size: 14, color: _primary),
              ),
              const SizedBox(width: 8),
              const Text('Filter Records',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
              const Spacer(),
              if (_activeFilterCount > 0)
                GestureDetector(
                  onTap: _clearAllFilters,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withAlpha(20),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFEF4444).withAlpha(51)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.close_rounded, size: 11, color: Color(0xFFEF4444)),
                        SizedBox(width: 3),
                        Text('Reset', style: TextStyle(fontSize: 10, color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _buildFilterColumn('Employee', Icons.person_search_outlined,
                  selectedEmployee != 'All', _buildEmployeePicker())),
              const SizedBox(width: 10),
              Expanded(child: _buildFilterColumn('Status', Icons.flag_outlined,
                  selectedStatus != 'All', _buildStatusPicker())),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildFilterColumn('Year', Icons.calendar_today_outlined,
                  selectedYear != 'All', _buildYearPicker())),
              const SizedBox(width: 10),
              Expanded(child: _buildFilterColumn('Month', Icons.date_range_outlined,
                  selectedMonth != 'All', _buildMonthPicker())),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterColumn(String title, IconData icon, bool isActive, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: isActive ? _primary : _textMuted),
            const SizedBox(width: 4),
            Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: isActive ? _primary : _textMuted)),
            if (isActive) ...[
              const SizedBox(width: 4),
              Container(width: 6, height: 6,
                  decoration: const BoxDecoration(color: _primary, shape: BoxShape.circle)),
            ],
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _buildEmployeePicker() {
    final isActive = selectedEmployee != 'All';
    return GestureDetector(
      onTap: _isLoadingEmployees ? null : _showEmployeeBottomSheet,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 44,
        decoration: BoxDecoration(
          color: isActive ? _primary.withAlpha(15) : _surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isActive ? _primary.withAlpha(115) : _border, width: isActive ? 1.5 : 1),
          boxShadow: isActive
              ? [BoxShadow(color: _primary.withAlpha(26), blurRadius: 6, offset: const Offset(0, 2))]
              : [],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            _isLoadingEmployees
                ? const SizedBox(width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: _primary))
                : Icon(isActive ? Icons.person_rounded : Icons.person_search_outlined,
                size: 16, color: isActive ? _primary : _textMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _isLoadingEmployees ? 'Loading...' : (selectedEmployee ?? 'All'),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: isActive ? _primary : _textDark,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500),
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: isActive ? _primary : _textMuted),
          ],
        ),
      ),
    );
  }

  void _showEmployeeBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EmployeePickerSheet(
        options: _employeeOptions,
        selected: selectedEmployee ?? 'All',
        onSelect: (val) => _applyLocalFilter(() => selectedEmployee = val),
      ),
    );
  }

  Widget _buildStatusPicker() {
    const items = ['All', 'Approved', 'Pending', 'Rejected'];
    final val = items.contains(selectedStatus) ? selectedStatus! : 'All';
    final isActive = val != 'All';
    return GestureDetector(
      onTap: () => _showSimplePickerSheet(
        title: 'Select Status', subtitle: 'Filter by approval status',
        icon: Icons.flag_outlined, options: items, selected: val,
        onSelect: (v) => _applyLocalFilter(() => selectedStatus = v),
      ),
      child: _pickerButton(label: val, isActive: isActive,
          icon: isActive ? Icons.flag_rounded : Icons.flag_outlined),
    );
  }

  Widget _buildYearPicker() {
    final isActive = selectedYear != 'All';
    return GestureDetector(
      onTap: () => _showSimplePickerSheet(
        title: 'Select Year', subtitle: 'Pick a year to filter',
        icon: Icons.calendar_today_outlined, options: _yearOptions,
        selected: selectedYear ?? 'All',
        onSelect: (v) => _applyLocalFilter(() => selectedYear = v),
      ),
      child: _pickerButton(label: selectedYear ?? 'All', isActive: isActive,
          icon: isActive ? Icons.event_rounded : Icons.calendar_today_outlined),
    );
  }

  Widget _buildMonthPicker() {
    final isActive = selectedMonth != 'All';
    return GestureDetector(
      onTap: () => _showSimplePickerSheet(
        title: 'Select Month', subtitle: 'Pick a month to filter',
        icon: Icons.date_range_outlined, options: _monthNames,
        selected: selectedMonth ?? 'All',
        onSelect: (v) => _applyLocalFilter(() => selectedMonth = v),
      ),
      child: _pickerButton(label: selectedMonth ?? 'All', isActive: isActive,
          icon: isActive ? Icons.today_rounded : Icons.date_range_outlined),
    );
  }

  Widget _pickerButton({required String label, required bool isActive, required IconData icon}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 44,
      decoration: BoxDecoration(
        color: isActive ? _primary.withAlpha(15) : _surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isActive ? _primary.withAlpha(115) : _border, width: isActive ? 1.5 : 1),
        boxShadow: isActive
            ? [BoxShadow(color: _primary.withAlpha(26), blurRadius: 6, offset: const Offset(0, 2))]
            : [],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isActive ? _primary : _textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: isActive ? _primary : _textDark,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500)),
          ),
          Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: isActive ? _primary : _textMuted),
        ],
      ),
    );
  }

  void _showSimplePickerSheet({
    required String title, required String subtitle, required IconData icon,
    required List<String> options, required String selected, required ValueChanged<String> onSelect,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SimplePickerSheet(
        title: title, subtitle: subtitle, icon: icon,
        options: options, selected: selected, onSelect: onSelect,
      ),
    );
  }

  // ── State widgets ────────────────────────────────────────────
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(_errorMessage!,
              style: const TextStyle(fontSize: 13, color: _textMuted), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _fetchRecords,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary, foregroundColor: Colors.white, elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          const Text('No records found',
              style: TextStyle(color: _textDark, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          const Text('Try adjusting your filters',
              style: TextStyle(color: _textMuted, fontSize: 12)),
          if (_activeFilterCount > 0) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _clearAllFilters,
              icon: const Icon(Icons.filter_alt_off, size: 14),
              label: const Text('Clear Filters', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary, foregroundColor: Colors.white, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Support card with Edit + Delete ─────────────────────────
  Widget _buildSupportCard(OnsideSupportRecord record) {
    final statusInfo = _statusStyle(record.status);
    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('#${record.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: _primary)),
              _buildStatusBadge(record.status, statusInfo),
            ],
          ),
          const Divider(height: 20),
          _infoRow(Icons.calendar_today,       'Request Date',  record.requestDate),
          _infoRow(Icons.person,               'Employee Name', record.employeeName),
          _infoRow(Icons.timelapse,            'Period',        record.period),
          _infoRow(Icons.access_time,          'Time',          record.time),
          _infoRow(Icons.business,             'Client Company',record.clientCompany),
          _infoRow(Icons.build_outlined,       'Support Type',  record.supportType),
          _infoRow(Icons.description_outlined, 'Purpose',       record.purpose),
          const SizedBox(height: 10),

          // ── Action row: Detail | Edit | Delete ───────────────
          Row(
            children: [
              // Detail button
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () => _showDetailDialog(record),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Detail',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Edit button → OnsiteReviewPage
              SizedBox(
                height: 34, width: 36,
                child: OutlinedButton(
                  onPressed: () async {
                    final updated = await Navigator.push<OnsideSupportRecord>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OnsiteReviewPage(record: record),
                      ),
                    );
                    if (updated != null && mounted) setState(() {});
                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    side: BorderSide(color: _primary.withAlpha(100)),
                    backgroundColor: _primary.withAlpha(18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Icon(Icons.info, size: 16, color: _primary),
                ),
              ),
              const SizedBox(width: 8),

              // Delete button
              SizedBox(
                height: 34, width: 36,
                child: OutlinedButton(
                  onPressed: () => _confirmDelete(record),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    side: const BorderSide(color: Color(0x33EF4444)),
                    backgroundColor: const Color(0x12EF4444),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Icon(Icons.delete_outline_rounded,
                      size: 16, color: Color(0xFFEF4444)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Confirm delete ───────────────────────────────────────────
  void _confirmDelete(OnsideSupportRecord record) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 22),
            SizedBox(width: 8),
            Text('Delete Record',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Are you sure you want to delete support request '
              '#${record.id} for ${record.employeeName}?\n'
              'This action cannot be undone.',
          style: const TextStyle(fontSize: 13, color: _textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: _textMuted)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              setState(() => _allRecords.remove(record));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Record #${record.id} deleted.'),
                  backgroundColor: const Color(0xFFEF4444),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            icon: const Icon(Icons.delete_outline_rounded, size: 15, color: Colors.white),
            label: const Text('Delete',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444), elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, Map<String, dynamic> info) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: (info['color'] as Color).withAlpha(26),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(status,
          style: TextStyle(color: info['color'] as Color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }

  Map<String, dynamic> _statusStyle(String status) {
    switch (status) {
      case 'Approved': return {'color': const Color(0xFF22C55E)};
      case 'Rejected': return {'color': const Color(0xFFEF4444)};
      default:         return {'color': const Color(0xFFF59E0B)};
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: _textMuted),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontSize: 12, color: _textMuted)),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _textDark),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(OnsideSupportRecord record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final statusInfo = _statusStyle(record.status);
          final isPending  = record.status == 'Pending';

          void changeStatus(String newStatus) {
            final label = newStatus == 'Approved' ? 'Approve' : 'Reject';
            final color = newStatus == 'Approved'
                ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Row(
                  children: [
                    Icon(newStatus == 'Approved'
                        ? Icons.check_circle_outline : Icons.cancel_outlined,
                        color: color, size: 22),
                    const SizedBox(width: 8),
                    Text('$label Request',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                content: Text(
                  'Are you sure you want to $label support request #${record.id} for ${record.employeeName}?',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF8C97A8)),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF8C97A8))),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() => record.status = newStatus);
                      setSheetState(() {});
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(label,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2)),
                ),
                Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: _primary.withAlpha(26), borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.support_agent, color: _primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Support #${record.id}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
                          const SizedBox(height: 2),
                          Text(record.clientCompany,
                              style: const TextStyle(fontSize: 12, color: _textMuted)),
                        ],
                      ),
                    ),
                    _buildStatusBadge(record.status, statusInfo),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surface, borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _detailCell(Icons.person_outline, 'Employee', record.employeeName)),
                          const SizedBox(width: 12),
                          Expanded(child: _detailCell(Icons.calendar_today_outlined, 'Request Date', record.requestDate)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _detailCell(Icons.timelapse_outlined, 'Period', record.period)),
                          const SizedBox(width: 12),
                          Expanded(child: _detailCell(Icons.access_time_outlined, 'Time', record.time)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _detailCell(Icons.build_outlined, 'Support Type', record.supportType)),
                          const SizedBox(width: 12),
                          Expanded(child: _detailCell(Icons.business_outlined, 'Client', record.clientCompany)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surface, borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.description_outlined, size: 14, color: _textMuted),
                          SizedBox(width: 6),
                          Text('Purpose',
                              style: TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(record.purpose,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _textDark)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity, height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPending ? Colors.red : _primary,
                      elevation: 0,
                      side: isPending ? const BorderSide(color: Color(0xFFE4EAF2)) : BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('Close',
                        style: TextStyle(
                          color: isPending ? _textMuted : Colors.white70,
                          fontSize: 14, fontWeight: FontWeight.bold,
                        )),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detailCell(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: _textMuted),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _textDark),
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Searchable Employee Picker Bottom Sheet
// ═══════════════════════════════════════════════════════════════
class _EmployeePickerSheet extends StatefulWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const _EmployeePickerSheet({
    required this.options, required this.selected, required this.onSelect,
  });

  @override
  State<_EmployeePickerSheet> createState() => _EmployeePickerSheetState();
}

class _EmployeePickerSheetState extends State<_EmployeePickerSheet> {
  static const Color _primary  = Color(0xFF29ABE2);
  static const Color _surface  = Color(0xFFF8FAFD);
  static const Color _border   = Color(0xFFE4EAF2);
  static const Color _textDark = Color(0xFF1E2A3B);
  static const Color _textMuted= Color(0xFF8C97A8);

  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<String> get _filtered {
    if (_query.isEmpty) return widget.options;
    final q = _query.toLowerCase();
    return widget.options.where((e) => e.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: _primary.withAlpha(26), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.person_search_outlined, size: 18, color: _primary),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Select Employee',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
                      SizedBox(height: 2),
                      Text('Search by name', style: TextStyle(fontSize: 11, color: _textMuted)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _surface, borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _border),
                    ),
                    child: const Icon(Icons.close_rounded, size: 16, color: _textMuted),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(fontSize: 13, color: _textDark),
              decoration: InputDecoration(
                hintText: 'Search employee name...',
                hintStyle: const TextStyle(fontSize: 13, color: _textMuted),
                prefixIcon: const Icon(Icons.search_rounded, size: 18, color: _textMuted),
                suffixIcon: _query.isNotEmpty
                    ? GestureDetector(
                  onTap: () { _searchCtrl.clear(); setState(() => _query = ''); },
                  child: const Icon(Icons.close_rounded, size: 16, color: _textMuted),
                ) : null,
                filled: true, fillColor: _surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _primary, width: 1.5)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(children: [
              Text('${filtered.length} employee${filtered.length == 1 ? '' : 's'}',
                  style: const TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w500)),
            ]),
          ),
          const Divider(height: 1, color: _border),
          Flexible(
            child: filtered.isEmpty
                ? const Padding(
              padding: EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.search_off_rounded, size: 36, color: Color(0xFFCDD5E0)),
                SizedBox(height: 8),
                Text('No employees found', style: TextStyle(fontSize: 13, color: _textMuted)),
              ]),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final name = filtered[i];
                final isSelected = name == widget.selected;
                final isAll = name == 'All';
                return InkWell(
                  onTap: () { widget.onSelect(name); Navigator.pop(context); },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? _primary.withAlpha(20) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected ? Border.all(color: _primary.withAlpha(64)) : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34, height: 34,
                          decoration: BoxDecoration(
                            color: isSelected ? _primary.withAlpha(38) : _surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: isSelected ? _primary.withAlpha(76) : _border),
                          ),
                          child: Center(
                            child: isAll
                                ? Icon(Icons.people_alt_outlined, size: 16,
                                color: isSelected ? _primary : _textMuted)
                                : Text(name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold,
                                    color: isSelected ? _primary : _textMuted)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(name,
                              style: TextStyle(fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                                  color: isSelected ? _primary : _textDark),
                              overflow: TextOverflow.ellipsis),
                        ),
                        if (isSelected)
                          Container(
                            width: 22, height: 22,
                            decoration: const BoxDecoration(color: _primary, shape: BoxShape.circle),
                            child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Generic Simple Picker (Year / Month / Status)
// ═══════════════════════════════════════════════════════════════
class _SimplePickerSheet extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  static const Color _primary  = Color(0xFF29ABE2);
  static const Color _surface  = Color(0xFFF8FAFD);
  static const Color _border   = Color(0xFFE4EAF2);
  static const Color _textDark = Color(0xFF1E2A3B);
  static const Color _textMuted= Color(0xFF8C97A8);

  const _SimplePickerSheet({
    required this.title, required this.subtitle, required this.icon,
    required this.options, required this.selected, required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 16),
            decoration: BoxDecoration(color: _border, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: _primary.withAlpha(26), borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, size: 18, color: _primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(fontSize: 11, color: _textMuted)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _surface, borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _border),
                    ),
                    child: const Icon(Icons.close_rounded, size: 16, color: _textMuted),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _border),
          Flexible(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: options.length,
              itemBuilder: (_, i) {
                final option     = options[i];
                final isSelected = option == selected;
                return InkWell(
                  onTap: () { onSelect(option); Navigator.pop(context); },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? _primary.withAlpha(20) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected ? Border.all(color: _primary.withAlpha(64)) : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34, height: 34,
                          decoration: BoxDecoration(
                            color: isSelected ? _primary.withAlpha(38) : _surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: isSelected ? _primary.withAlpha(76) : _border),
                          ),
                          child: Center(
                            child: Icon(option == 'All' ? Icons.select_all_rounded : icon,
                                size: 15, color: isSelected ? _primary : _textMuted),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(option,
                              style: TextStyle(fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w400,
                                  color: isSelected ? _primary : _textDark)),
                        ),
                        if (isSelected)
                          Container(
                            width: 22, height: 22,
                            decoration: const BoxDecoration(color: _primary, shape: BoxShape.circle),
                            child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Model
// ═══════════════════════════════════════════════════════════════
class OnsideSupportRecord {
  final String id;
  final String createdDate;
  final String empId;
  final String requester;      // API: requester
  final String position;       // API: position
  final String department;     // API: department
  final int companyId;         // API: companyId
  final String companyName;    // API: companyName
  final String comLocation;    // API: comLocation
  final String periodRequest;  // API: periodRequest
  final String startDate;      // API: startDate
  final String endDate;        // API: endDate
  final String startTime;      // API: startTime
  final String endTime;        // API: endTime
  final String supportType;    // API: supportType
  final String purpose;        // API: purpose
  final String attachment;     // API: attachment
  final List<String> supportDates; // API: supportDates
  String status;

  // ── kept for backward compat with existing list UI ──
  String get employeeName  => requester;
  String get clientCompany => companyName;
  String get period        => periodRequest;
  String get time          => '$startTime - $endTime';
  String get requestDate   => createdDate;

  OnsideSupportRecord({
    required this.id,
    required this.createdDate,
    required this.empId,
    required this.requester,
    required this.position,
    required this.department,
    required this.companyId,
    required this.companyName,
    required this.comLocation,
    required this.periodRequest,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.supportType,
    required this.purpose,
    required this.attachment,
    required this.supportDates,
    required this.status, required String employeeName, required String requestDate, required String time, required String clientCompany,
  });

  OnsideSupportRecord copyWith({
    String? id,
    String? createdDate,
    String? empId,
    String? requester,
    String? position,
    String? department,
    int? companyId,
    String? companyName,
    String? comLocation,
    String? periodRequest,
    String? startDate,
    String? endDate,
    String? startTime,
    String? endTime,
    String? supportType,
    String? purpose,
    String? attachment,
    List<String>? supportDates,
    String? status,
  }) {
    return OnsideSupportRecord(
      id:            id            ?? this.id,
      createdDate:   createdDate   ?? this.createdDate,
      empId:         empId         ?? this.empId,
      requester:     requester     ?? this.requester,
      position:      position      ?? this.position,
      department:    department    ?? this.department,
      companyId:     companyId     ?? this.companyId,
      companyName:   companyName   ?? this.companyName,
      comLocation:   comLocation   ?? this.comLocation,
      periodRequest: periodRequest ?? this.periodRequest,
      startDate:     startDate     ?? this.startDate,
      endDate:       endDate       ?? this.endDate,
      startTime:     startTime     ?? this.startTime,
      endTime:       endTime       ?? this.endTime,
      supportType:   supportType   ?? this.supportType,
      purpose:       purpose       ?? this.purpose,
      attachment:    attachment    ?? this.attachment,
      supportDates:  supportDates  ?? this.supportDates,
      status:        status        ?? this.status, employeeName: '', requestDate: '', time: '', clientCompany: '',
    );
  }

  factory OnsideSupportRecord.fromJson(Map<String, dynamic> json) {
    debugPrint('📋 OnsideSupportRecord JSON: $json');

    String get(List<String> keys, [String fallback = '']) {
      for (final k in keys) {
        if (json[k] != null && json[k].toString().isNotEmpty) return json[k].toString();
      }
      return fallback;
    }

    // Parse supportDates array from API
    List<String> supportDates = [];
    final rawDates = json['supportDates'];
    if (rawDates is List) {
      for (final d in rawDates) {
        if (d is Map && d['supportDate'] != null) {
          supportDates.add(d['supportDate'].toString());
        } else if (d is String) {
          supportDates.add(d);
        }
      }
    }

    String status = get(['approvalStatus', 'status', 'requestStatus'], 'Pending');
    if (status.isEmpty || status == 'null') status = 'Pending';

    return OnsideSupportRecord(
      id:            get(['id', 'no', 'onsideId', 'supportId'], '0'),
      createdDate:   get(['createdDate', 'requestDate', 'request_date', 'date'], '-'),
      empId:         get(['empId', 'EmpId', 'userId'], ''),
      requester:     get(['requester', 'empName', 'employeeName', 'userName'], 'Unknown'),
      position:      get(['position', 'Position', 'jobTitle'], ''),
      department:    get(['department', 'Department', 'dept'], ''),
      companyId:     int.tryParse(get(['companyId', 'comId'], '0')) ?? 0,
      companyName:   get(['companyName', 'comName', 'clientCompany', 'company'], 'Not specified'),
      comLocation:   get(['comLocation', 'location', 'comLoc'], ''),
      periodRequest: get(['periodRequest', 'period', 'supportPeriod'], 'Not specified'),
      startDate:     get(['startDate', 'start_date', 'supportDate'], '-'),
      endDate:       get(['endDate', 'end_date'], '-'),
      startTime:     get(['startTime', 'start_time', 'timeStart'], '08:30:00'),
      endTime:       get(['endTime', 'end_time', 'timeEnd'], '17:00:00'),
      supportType:   get(['supportType', 'type', 'support_type'], 'Not specified'),
      purpose:       get(['purpose', 'reason', 'description', 'remark'], 'No description'),
      attachment:    get(['attachment'], ''),
      supportDates:  supportDates,
      status:        status, employeeName: '', requestDate: '', time: '', clientCompany: '',
    );
  }
}

  get attachment => null;


