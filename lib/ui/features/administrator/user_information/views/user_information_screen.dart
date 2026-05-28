import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';
import '../../../home/views/home_screen.dart';


class UserInformationPage extends StatefulWidget {
  const UserInformationPage({super.key});

  @override
  State<UserInformationPage> createState() => _UserInformationPageState();
}

class _UserInformationPageState extends State<UserInformationPage> {
  static const Color _primary = Color(0xFF1A73E8);
  static const Color _surface = Color(0xFFF8FAFC);
  static const Color _border = Color(0xFFE2E8F0);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  int currentPage = 1;
  static const int _itemsPerPage = 5;

  String? selectedDepartment;
  String? selectedPosition;

  // Search controller
  final TextEditingController _searchController = TextEditingController();

  // API Data
  List<Map<String, dynamic>> _users = [];
  List<String> _departmentOptions = [];
  List<String> _positionOptions = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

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

      debugPrint('Users response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> raw = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['Data'] ??
            decoded['employees'] ?? decoded['Employees'] ??
            decoded['result'] ?? decoded['Result'] ?? []);

        debugPrint('✅ Found ${raw.length} users');

        final List<Map<String, dynamic>> users = [];
        final Set<String> departments = {};
        final Set<String> positions = {};

        for (var item in raw) {
          if (item is Map<String, dynamic>) {
            final name = (item['empName'] ??
                item['userName'] ??
                item['UserName'] ??
                item['fullName'] ??
                item['FullName'] ??
                '').toString().trim();

            final department = (item['deptName'] ??
                item['departmentName'] ??
                item['DepartmentName'] ??
                item['department'] ??
                '').toString().trim();

            final position = (item['position'] ??
                item['jobTitle'] ??
                item['Position'] ??
                '').toString().trim();

            final email = (item['email'] ??
                item['Email'] ??
                '${name.replaceAll(' ', '')}@icckh.com').toString().trim();

            final username = (item['userName'] ??
                item['UserName'] ??
                name.replaceAll(' ', '')).toString().trim();

            final createDate = item['createDate'] != null
                ? _formatDate(item['createDate'].toString())
                : _formatDate(DateTime.now().toString());

            if (name.isNotEmpty) {
              users.add({
                'name': name,
                'initials': _getInitials(name),
                'role': '$department | $position',
                'email': email,
                'username': username,
                'department': department.isNotEmpty ? department : 'N/A',
                'position': position.isNotEmpty ? position : 'Staff',
                'locked': item['isLocked'] == true ? 'Yes' : 'No',
                'superuser': item['isAdmin'] == true ? 'Yes' : 'No',
                'createDate': createDate,
                'expanded': false,
              });

              if (department.isNotEmpty) departments.add(department);
              if (position.isNotEmpty) positions.add(position);
            }
          }
        }

        setState(() {
          _users = users;
          _departmentOptions = departments.toList()..sort();
          _positionOptions = positions.toList()..sort();
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      debugPrint('❌ _fetchUsers error: $e');
      setState(() {
        _users = _getMockUsers();
        _departmentOptions = ['IT', 'HR', 'Finance'];
        _positionOptions = ['Developer', 'Manager', 'Designer', 'Accountant', 'Recruiter', 'Analyst'];
        _error = 'Using demo data. API connection failed.';
        _isLoading = false;
      });
    }
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${date.day}-${months[date.month - 1]}-${date.year}';
    } catch (e) {
      return '01-Jan-2026';
    }
  }

  List<Map<String, dynamic>> _getMockUsers() {
    return [
      {
        'name': 'Bo Polin', 'initials': 'BP', 'role': 'Developer | Developer',
        'email': 'bopolin3@gmail.com', 'username': 'BoPolin',
        'department': 'IT', 'position': 'Developer',
        'locked': 'No', 'superuser': 'No', 'createDate': '17-Mar-2026', 'expanded': false,
      },
      {
        'name': 'Srey Leak', 'initials': 'SL', 'role': 'HR | Manager',
        'email': 'sreyleak@gmail.com', 'username': 'SreyLeak',
        'department': 'HR', 'position': 'Manager',
        'locked': 'No', 'superuser': 'No', 'createDate': '01-Jan-2026', 'expanded': false,
      },
      {
        'name': 'Dara Chan', 'initials': 'DC', 'role': 'Finance | Accountant',
        'email': 'darachan@gmail.com', 'username': 'DaraChan',
        'department': 'Finance', 'position': 'Accountant',
        'locked': 'Yes', 'superuser': 'No', 'createDate': '15-Feb-2026', 'expanded': false,
      },
      {
        'name': 'Kosal Meng', 'initials': 'KM', 'role': 'IT | Developer',
        'email': 'kosalmeng@gmail.com', 'username': 'KosalMeng',
        'department': 'IT', 'position': 'Developer',
        'locked': 'No', 'superuser': 'Yes', 'createDate': '10-Mar-2026', 'expanded': false,
      },
      {
        'name': 'Pisey Nou', 'initials': 'PN', 'role': 'IT | Designer',
        'email': 'pisenou@gmail.com', 'username': 'PiseyNou',
        'department': 'IT', 'position': 'Designer',
        'locked': 'No', 'superuser': 'No', 'createDate': '20-Mar-2026', 'expanded': false,
      },
    ];
  }

  // Filtered list
  List<Map<String, dynamic>> get _filteredUsers {
    final query = _searchController.text.toLowerCase().trim();
    return _users.where((u) {
      final matchDept = selectedDepartment == null || u['department'] == selectedDepartment;
      final matchPos = selectedPosition == null || u['position'] == selectedPosition;
      final matchSearch = query.isEmpty ||
          (u['name']?.toString().toLowerCase().contains(query) ?? false) ||
          (u['username']?.toString().toLowerCase().contains(query) ?? false) ||
          (u['email']?.toString().toLowerCase().contains(query) ?? false) ||
          (u['role']?.toString().toLowerCase().contains(query) ?? false) ||
          (u['position']?.toString().toLowerCase().contains(query) ?? false);
      return matchDept && matchPos && matchSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredUsers;
    final int totalPages = filtered.isEmpty ? 1 : (filtered.length / _itemsPerPage).ceil().clamp(1, 999);
    final int startIndex = (currentPage - 1) * _itemsPerPage;
    final paginated = filtered.skip(startIndex).take(_itemsPerPage).toList();

    return BodyPage(
      title: const Center(
        child: Text(
          'USER INFORMATION',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5),
        ),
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
          _buildFilterPanel(),
          if (_error != null) _buildErrorBanner(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Text(
                  '${filtered.length} user${filtered.length != 1 ? 's' : ''} found',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                if (_searchController.text.isNotEmpty || selectedDepartment != null || selectedPosition != null)
                  GestureDetector(
                    onTap: () => setState(() {
                      _searchController.clear();
                      selectedDepartment = null;
                      selectedPosition = null;
                      currentPage = 1;
                    }),
                    child: Text(
                      'Clear filters',
                      style: TextStyle(fontSize: 12, color: _primary, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person_search_rounded, size: 56, color: Colors.grey.shade200),
                  const SizedBox(height: 12),
                  Text(
                    _searchController.text.isNotEmpty
                        ? 'No users match "${_searchController.text}"'
                        : 'No users found',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemCount: paginated.length,
              itemBuilder: (context, index) {
                final user = paginated[index];
                final realIndex = _users.indexWhere((u) => u['username'] == user['username']);
                return _userCard(realIndex, user);
              },
            ),
          ),
          if (filtered.isNotEmpty && !_isLoading)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _border)),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 8, offset: const Offset(0, -2))],
              ),
              child: SafeArea(
                top: false,
                child: PaginationWidget(
                  currentPage: currentPage,
                  totalPages: totalPages,
                  onPrev: currentPage > 1 ? () => setState(() => currentPage--) : null,
                  onNext: currentPage < totalPages ? () => setState(() => currentPage++) : null,
                  onPageTap: (page) => setState(() => currentPage = page),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
    );
  }

  // ── FILTER PANEL ──────────────────────────────────────────────────────────
  Widget _buildFilterPanel() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          // Search bar
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => currentPage = 1),
              decoration: InputDecoration(
                hintText: 'Search by name, email, role...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: Colors.grey.shade400),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                  onPressed: () => setState(() {
                    _searchController.clear();
                    currentPage = 1;
                  }),
                )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Professional animated dropdowns
          Row(
            children: [
              Expanded(
                child: _buildAnimatedDropdown(
                  label: 'Department',
                  value: selectedDepartment,
                  options: _departmentOptions,
                  icon: Icons.business_outlined,
                  onSelect: (v) => setState(() { selectedDepartment = v; currentPage = 1; }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildAnimatedDropdown(
                  label: 'Position',
                  value: selectedPosition,
                  options: _positionOptions,
                  icon: Icons.work_outline,
                  onSelect: (v) => setState(() { selectedPosition = v; currentPage = 1; }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── PROFESSIONAL ANIMATED DROPDOWN ────────────────────────────────────────
  Widget _buildAnimatedDropdown({
    required String label,
    required String? value,
    required List<String> options,
    required IconData icon,
    required void Function(String?) onSelect,
  }) {
    final isActive = value != null;

    return GestureDetector(
      onTap: () => _showDropdownSheet(
        title: label,
        options: options,
        selected: value,
        icon: icon,
        onSelect: onSelect,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? _primary.withAlpha(10) : _surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? _primary.withAlpha(102) : _border,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isActive ? _primary : Colors.grey.shade400),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value ?? 'All $label',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                  color: isActive ? const Color(0xFF1A1A2E) : Colors.grey.shade500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: isActive ? _primary.withAlpha(26) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: isActive ? _primary : Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── PROFESSIONAL MODAL BOTTOM SHEET DROPDOWN ──────────────────────────────
  void _showDropdownSheet({
    required String title,
    required List<String> options,
    required String? selected,
    required IconData icon,
    required void Function(String?) onSelect,
  }) {
    // Add "All" option at the beginning
    final fullOptions = ['All $title', ...options];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String searchQuery = '';
        final selectedValue = selected ?? 'All $title';

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = fullOptions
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: _primary.withAlpha(26),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(icon, color: _primary, size: 17),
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
                  if (fullOptions.length > 8)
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
                  if (fullOptions.length > 8) const SizedBox(height: 10),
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
                        if (selectedValue != 'All $title') ...[
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              onSelect(null);
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Clear selection',
                              style: TextStyle(
                                fontSize: 11,
                                color: _primary,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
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
                        final isSelected = item == selectedValue;
                        final isAllOption = item == 'All $title';
                        final displayItem = isAllOption ? 'All' : item;
                        final initial = displayItem.isNotEmpty ? displayItem[0].toUpperCase() : '?';

                        return InkWell(
                          onTap: () {
                            if (isAllOption) {
                              onSelect(null);
                            } else {
                              onSelect(item);
                            }
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? _primary.withAlpha(15) : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(color: _primary.withAlpha(64))
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? _primary.withAlpha(38)
                                        : Colors.grey.shade100,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? _primary.withAlpha(76)
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      initial,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? _primary : Colors.grey.shade500,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    displayItem,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      color: isSelected ? _primary : const Color(0xFF2D2D2D),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: _primary,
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

  // ── USER CARD ─────────────────────────────────────────────────────────────
  Widget _userCard(int index, Map<String, dynamic> user) {
    final bool expanded = user['expanded'] ?? false;
    final bool isLocked = user['locked'] == 'Yes';
    final bool isSuperuser = user['superuser'] == 'Yes';

    final List<Color> avatarColors = [
      const Color(0xFF1A73E8), const Color(0xFF00897B),
      const Color(0xFF8E24AA), const Color(0xFFFB8C00),
      const Color(0xFFE53935), const Color(0xFF00ACC1),
    ];
    final Color avatarColor = avatarColors[index % avatarColors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: avatarColor.withAlpha(31),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user['initials'],
                    style: TextStyle(color: avatarColor, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
                      ),
                      const SizedBox(height: 3),
                      Text(user['role'], style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          if (isSuperuser)
                            _badge('Superuser', const Color(0xFF8E24AA)),
                          if (isSuperuser) const SizedBox(width: 6),
                          if (isLocked)
                            _badge('Locked', Colors.red)
                          else
                            _badge('Active', const Color(0xFF00897B)),
                        ],
                      ),
                    ],
                  ),
                ),
                Tooltip(
                  message: 'Change Password',
                  child: GestureDetector(
                    onTap: () => _showChangePasswordDialog(user),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A73E8), Color(0xFF0D5BBD)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [BoxShadow(color: _primary.withAlpha(76), blurRadius: 6, offset: const Offset(0, 3))],
                      ),
                      child: const Icon(Icons.key_rounded, size: 18, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _users[index]['expanded'] = !expanded),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: expanded ? _primary.withAlpha(20) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: expanded ? _primary : Colors.grey.shade500,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (expanded) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Column(
                children: [
                  _infoRow(Icons.email_outlined, 'Email', user['email'], isFirst: true),
                  _infoRow(Icons.person_outline, 'Username', user['username']),
                  _infoRow(Icons.business_center_outlined, 'Position', user['position']),
                  _infoRow(Icons.lock_outline, 'Locked', user['locked']),
                  _infoRow(Icons.verified_user_outlined, 'Superuser', user['superuser']),
                  _infoRow(Icons.calendar_today_outlined, 'Created', user['createDate'], isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, {bool isFirst = false, bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: Border(
          top: isFirst ? BorderSide.none : BorderSide(color: _border, width: 0.8),
        ),
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(12) : Radius.zero,
          bottom: isLast ? const Radius.circular(12) : Radius.zero,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _primary.withAlpha(20),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 14, color: _primary),
          ),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  // ── CHANGE PASSWORD DIALOG ─────────────────────────────────────────────────
  void _showChangePasswordDialog(Map<String, dynamic> user) {
    bool resetPassword = false;
    bool setETicketUser = true;
    bool showNewPassword = false;
    bool showConfirmPassword = false;
    final eTicketController = TextEditingController(text: 'ICC${user['username']}');
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: _primary.withAlpha(26), borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.manage_accounts, color: _primary, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text('Change Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _primary)),
                        const Spacer(),
                        IconButton(icon: const Icon(Icons.close, color: Colors.grey, size: 20), onPressed: () => Navigator.pop(ctx)),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _dialogLabel('Full Name'), const SizedBox(height: 6), _readOnlyField(user['name']),
                        const SizedBox(height: 12),
                        _dialogLabel('User Name'), const SizedBox(height: 6), _readOnlyField(user['username']),
                        const SizedBox(height: 12),
                        _dialogLabel('Position'), const SizedBox(height: 6), _readOnlyField(user['position'] ?? ''),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Checkbox(
                              value: resetPassword,
                              activeColor: _primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              onChanged: (v) => setDialogState(() {
                                resetPassword = v ?? false;
                                if (!resetPassword) { newPasswordController.clear(); confirmPasswordController.clear(); }
                              }),
                            ),
                            const Text('Reset Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          ],
                        ),
                        if (resetPassword) ...[
                          const SizedBox(height: 4),
                          _dialogLabel('New Password'), const SizedBox(height: 6),
                          TextFormField(
                            controller: newPasswordController,
                            obscureText: !showNewPassword,
                            style: const TextStyle(fontSize: 13),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please enter a new password';
                              if (v.length < 6) return 'Password must be at least 6 characters';
                              return null;
                            },
                            decoration: _passwordInputDecoration('Enter new password', showNewPassword, () => setDialogState(() => showNewPassword = !showNewPassword)),
                          ),
                          const SizedBox(height: 12),
                          _dialogLabel('Confirm Password'), const SizedBox(height: 6),
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: !showConfirmPassword,
                            style: const TextStyle(fontSize: 13),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please confirm your password';
                              if (v != newPasswordController.text) return 'Passwords do not match';
                              return null;
                            },
                            decoration: _passwordInputDecoration('Re-enter new password', showConfirmPassword, () => setDialogState(() => showConfirmPassword = !showConfirmPassword)),
                          ),
                        ],
                        Divider(color: Colors.grey.shade200, height: 24),
                        Row(
                          children: [
                            Checkbox(
                              value: setETicketUser,
                              activeColor: _primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                              onChanged: (v) => setDialogState(() => setETicketUser = v ?? false),
                            ),
                            const Text('Set eTicket User', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        if (setETicketUser) ...[
                          const SizedBox(height: 8),
                          _dialogLabel('eTicket User'), const SizedBox(height: 6),
                          TextField(
                            controller: eTicketController,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              filled: true, fillColor: Colors.white, isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _primary, width: 1.5)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'This username will be used to log in to the eLeave system.',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _primary),
                            foregroundColor: _primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          ),
                          onPressed: () {
                            if (resetPassword && !formKey.currentState!.validate()) return;
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(resetPassword ? 'Password reset for ${user['name']}' : 'Saved successfully'),
                                backgroundColor: _primary,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          icon: const Icon(Icons.save, size: 16),
                          label: const Text('Save', style: TextStyle(fontSize: 13)),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red),
                            foregroundColor: Colors.red,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel', style: TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _passwordInputDecoration(String hint, bool show, VoidCallback toggle) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
      filled: true, fillColor: Colors.white, isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      suffixIcon: IconButton(
        icon: Icon(show ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: Colors.grey.shade500),
        onPressed: toggle,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _primary, width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.red, width: 1.2)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.red, width: 1.5)),
    );
  }

  Widget _dialogLabel(String text) => Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E)));

  Widget _readOnlyField(String value) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
    child: Text(value, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
  );
}