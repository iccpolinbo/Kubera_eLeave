import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';
import '../../../home/views/home_screen.dart';


class ForecastActivitiesPage extends StatefulWidget {
  const ForecastActivitiesPage({super.key});

  @override
  State<ForecastActivitiesPage> createState() => _ForecastActivitiesPageState();
}

class _ForecastActivitiesPageState extends State<ForecastActivitiesPage> {
  static const Color primaryBlue  = Color(0xFF0EA5E9);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight  = Color(0xFFE2E8F0);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  // Filter state
  String selectedType      = 'All';
  String selectedRequester = 'All';
  String selectedYear      = '2026';
  String selectedStatus    = 'All';
  String searchQuery       = '';

  // Pagination state
  int _currentPage         = 1;
  static const int _itemsPerPage = 5;

  // API Data
  List<String> _requesterOptions = ['All'];
  List<Map<String, String>> _allActivities = [];
  bool _loadingData = true;
  bool _loadingFilters = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchRequesters();
    _fetchActivities();
  }

  // ── FETCH REQUESTERS FROM API ─────────────────────────────────────────────
  Future<void> _fetchRequesters() async {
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

        // Extract unique employee names
        final Set<String> employeeSet = {};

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

            if (empName.isNotEmpty) {
              employeeSet.add(empName);
            }
          }
        }

        final List<String> requesters = ['All', ...employeeSet.toList()..sort()];
        debugPrint('✅ Requesters loaded: ${requesters.length}');

        if (mounted) {
          setState(() {
            _requesterOptions = requesters;
            _loadingFilters = false;
          });
        }
      } else {
        throw Exception('Failed to load requesters');
      }
    } catch (e) {
      debugPrint('❌ _fetchRequesters error: $e');
      if (mounted) {
        setState(() {
          _requesterOptions = ['All', 'Bo Polin', 'Sara Kim', 'John Doe'];
          _loadingFilters = false;
        });
      }
    }
  }

  // ── FETCH ACTIVITIES FROM API ────────────────────────────────────────────
  Future<void> _fetchActivities() async {
    setState(() { _loadingData = true; _error = null; });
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

      debugPrint('Leave requests response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> raw = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['Data'] ?? decoded['result'] ?? decoded['items'] ?? []);

        debugPrint('📋 Found ${raw.length} leave requests');

        final List<Map<String, String>> activities = [];

        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            final activity = _parseActivityFromJson(item);
            if (activity.isNotEmpty) {
              activities.add(activity);
            }
          }
        }

        if (mounted) {
          setState(() {
            _allActivities = activities;
            _loadingData = false;
          });
        }
      } else {
        // Use mock data if API fails
        setState(() {
          _allActivities = _getMockData();
          _loadingData = false;
        });
      }
    } catch (e) {
      debugPrint('❌ _fetchActivities error: $e');
      if (mounted) {
        setState(() {
          _allActivities = _getMockData();
          _error = 'Using demo data. API connection failed.';
          _loadingData = false;
        });
      }
    }
  }

  Map<String, String> _parseActivityFromJson(Map<String, dynamic> json) {
    final requester = (json['empName'] ??
        json['userName'] ??
        json['requester'] ??
        'Unknown').toString();

    final startDate = json['startDate'] != null ? DateTime.tryParse(json['startDate'].toString()) : null;
    final endDate = json['endDate'] != null ? DateTime.tryParse(json['endDate'].toString()) : null;

    String period = '';
    if (startDate != null) {
      if (endDate != null && startDate != endDate) {
        period = '${_formatDate(startDate)} – ${_formatDate(endDate)}';
      } else {
        period = _formatDate(startDate);
      }
    }

    final year = startDate?.year.toString() ?? DateTime.now().year.toString();

    return {
      "name": requester,
      "position": json['position'] ?? json['jobTitle'] ?? 'Staff',
      "id": json['id']?.toString() ?? json['leaveId']?.toString() ?? 'N/A',
      "time": _getTimeAgo(startDate),
      "period": period,
      "details": json['leaveType']?.toString() ?? json['timeOffType']?.toString() ?? 'Leave',
      "reason": json['reason']?.toString() ?? json['reasonCode']?.toString() ?? 'Not specified',
      "status": json['status']?.toString() ?? json['appStatus']?.toString() ?? 'Pending',
      "year": year,
      "remarks": json['remarks']?.toString() ?? json['comments']?.toString() ?? '',
    };
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getTimeAgo(DateTime? date) {
    if (date == null) return 'Recently';
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 7) {
      return '${(diff.inDays / 7).floor()}w ago';
    } else if (diff.inDays > 0) {
      return '${diff.inDays}d ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours}h ago';
    } else {
      return 'Recently';
    }
  }

  List<Map<String, String>> _getMockData() {
    return [
      {
        "name": "Bo Polin",
        "position": "Software Developer",
        "id": "EMP001",
        "time": "3w ago",
        "period": "17–18 Apr 2026",
        "details": "Annual Leave",
        "reason": "Visit Home",
        "status": "Approved",
        "year": "2026",
        "remarks": "Dear Boss, I would like to ask permission."
      },
      {
        "name": "Sara Kim",
        "position": "UI/UX Designer",
        "id": "EMP002",
        "time": "1w ago",
        "period": "20–22 May 2026",
        "details": "Sick Leave",
        "reason": "Doctor Appointment",
        "status": "Pending",
        "year": "2026",
        "remarks": "I have a scheduled checkup."
      },
      {
        "name": "John Doe",
        "position": "Project Manager",
        "id": "EMP003",
        "time": "2d ago",
        "period": "25 May 2026",
        "details": "Personal Leave",
        "reason": "Family matters",
        "status": "Approved",
        "year": "2026",
        "remarks": "Need to attend family event."
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    // ── FILTERING LOGIC ──────────────────────────────────────
    final filteredList = _allActivities.where((item) {
      final matchesSearch = searchQuery.isEmpty ||
          item['name']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
          item['id']!.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesType = selectedType == 'All' ||
          item['details']!.toLowerCase().contains(selectedType.toLowerCase());

      final matchesRequester = selectedRequester == 'All' ||
          item['name'] == selectedRequester;

      final matchesYear = selectedYear == 'All' ||
          item['year'] == selectedYear;

      final matchesStatus = selectedStatus == 'All' ||
          item['status'] == selectedStatus;

      return matchesSearch && matchesType && matchesRequester && matchesYear && matchesStatus;
    }).toList();

    // ── PAGINATION CALCULATION ───────────────────────────────
    final totalPages = filteredList.isEmpty ? 1 : (filteredList.length / _itemsPerPage).ceil().clamp(1, 999);
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final paginatedList = filteredList.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text(
          'FORECAST ACTIVITIES',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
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
          // ── Filter section is fixed (not scrollable) ──────────
          _buildFilterSection(),

          // ── Total records count bar ───────────────────────────
          if (!_loadingData)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: primaryBlue.withAlpha(15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primaryBlue.withAlpha(50)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bar_chart_rounded, size: 15, color: primaryBlue),
                  const SizedBox(width: 6),
                  Text(
                    'Total Records: ${filteredList.length}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primaryBlue,
                    ),
                  ),
                  if (filteredList.length != _allActivities.length) ...[
                    const SizedBox(width: 4),
                    Text(
                      '(of ${_allActivities.length})',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blueGrey.shade400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // ── Scrollable list only ──────────────────────────────
          Expanded(
            child: _loadingData
                ? const Center(child: CircularProgressIndicator())
                : paginatedList.isEmpty
                ? const Center(child: Text("No records found", style: TextStyle(color: Colors.grey)))
                : ListView.separated(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: paginatedList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, index) => _activityCard(paginatedList[index]),
            ),
          ),

          if (filteredList.isNotEmpty && !_loadingData)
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

  // ── Filter Section ────────────────────────────────────────────────────
  Widget _buildFilterSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
      ),
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildAnimatedDropdown(
                label: 'Type',
                value: selectedType,
                options: const ['All', 'Leave', 'Onsite'],
                icon: Icons.category_outlined,
                onSelect: (v) => setState(() { selectedType = v; _currentPage = 1; }),
              )),
              const SizedBox(width: 10),
              Expanded(child: _buildAnimatedDropdown(
                label: 'Requester',
                value: selectedRequester,
                options: _requesterOptions,
                icon: Icons.person_outline,
                loading: _loadingFilters,
                onSelect: (v) => setState(() { selectedRequester = v; _currentPage = 1; }),
              )),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAnimatedDropdown(
                label: 'Year',
                value: selectedYear,
                options: const ['All', '2024', '2025', '2026', '2027'],
                icon: Icons.calendar_today,
                onSelect: (v) => setState(() { selectedYear = v; _currentPage = 1; }),
              )),
              const SizedBox(width: 10),
              Expanded(child: _buildAnimatedDropdown(
                label: 'Status',
                value: selectedStatus,
                options: const ['All', 'Approved', 'Pending', 'Rejected'],
                icon: Icons.flag_outlined,
                onSelect: (v) => setState(() { selectedStatus = v; _currentPage = 1; }),
              )),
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
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderLight),
      ),
      child: TextField(
        onChanged: (value) => setState(() {
          searchQuery = value;
          _currentPage = 1;
        }),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, size: 18, color: primaryBlue),
          hintText: "Search by name or ID...",
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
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
          Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          const SizedBox(height: 5),
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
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
        Text(label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        const SizedBox(height: 5),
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
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: isActive ? primaryBlue.withAlpha(10) : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isActive ? primaryBlue.withAlpha(102) : borderLight,
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 14, color: isActive ? primaryBlue : Colors.grey.shade400),
                const SizedBox(width: 6),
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
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: isActive ? primaryBlue : Colors.grey.shade400,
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

  // ── Activity Card ─────────────────────────────────────────────────────
  Widget _activityCard(Map<String, String> data) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderLight),
        boxShadow: [
          BoxShadow(
              blurRadius: 10,
              color: Colors.black.withAlpha(8),
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: primaryBlue.withAlpha(26),
                  child: Text(data['name']![0],
                      style: const TextStyle(
                          color: primaryBlue, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['name']!,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold)),
                      Text("${data['position']} • ID: ${data['id']}",
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                // ── Time label ──────────────────────────────────
                Text(data['time']!,
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
                const SizedBox(width: 8),
                // ── Info icon button ─────────────────────────────
                GestureDetector(
                  onTap: () => _showDetailSheet(data),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: primaryBlue.withAlpha(20),
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryBlue.withAlpha(20)),
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _tableHeader("ACTIVITY DETAILS"),
          _tableRow("Period",  data['period']!,  true),
          _tableRow("Type",    data['details']!, false),
          _tableRow("Reason",  data['reason']!,  true),
          _statusRow(data['status']!),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showDetailSheet(Map<String, String> data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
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
                  const Text('ACTIVITY DETAILS',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: primaryBlue, letterSpacing: 1)),
                  _buildStatusBadge(data['status']!),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: primaryBlue.withAlpha(26),
                        child: Text(data['name']![0],
                            style: const TextStyle(fontSize: 20, color: primaryBlue, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['name']!,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text(data['position']!,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                            Text("ID: ${data['id']}",
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildDetailTile('Leave Period', data['period']!, Icons.date_range),
                  const SizedBox(height: 16),
                  _buildDetailTile('Leave Type', data['details']!, Icons.category_outlined),
                  const SizedBox(height: 16),
                  _buildDetailTile('Reason', data['reason']!, Icons.notes_outlined),
                  const SizedBox(height: 16),
                  _buildDetailTile('Remarks', data['remarks']?.isNotEmpty == true ? data['remarks']! : 'No remarks provided', Icons.comment_outlined),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
              decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFF1F5F9)))),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.blueGrey)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF334155))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final Color color = status == 'Approved'
        ? Colors.green
        : status == 'Rejected'
        ? Colors.red
        : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(26), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(),
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
    );
  }

  Widget _tableHeader(String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: primaryBlue.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(title,
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: primaryBlue,
              letterSpacing: 0.5)),
    );
  }

  Widget _tableRow(String title, String value, bool isAlt) {
    return Container(
      color: isAlt ? surfaceColor : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 90,
              child: Text(title,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade500))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155)))),
        ],
      ),
    );
  }

  Widget _statusRow(String status) {
    final Color color = status == 'Approved'
        ? Colors.green
        : status == 'Rejected'
        ? Colors.red
        : Colors.orange;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
      child: Row(
        children: [
          SizedBox(
              width: 90,
              child: Text("Status",
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade500))),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
            decoration: BoxDecoration(
              color: color.withAlpha(26),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(status.toUpperCase(),
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w900, fontSize: 10)),
          ),
        ],
      ),
    );
  }
}