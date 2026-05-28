import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../../data/services/auth_service.dart';
import '../../../../shared_widgets/pagination.dart';
import '../../../body/views/body_screen.dart';
import '../Template/create_template/views/create_template_screen.dart';
import '../Template/update_template/views/update_template_screen.dart';
import '../stage/create_stage/views/create_stage_screen.dart';
import '../stage/update_stage/views/update_stage_screen.dart';

// ─── Models ───────────────────────────────────────────────────────────────────

class ApprovalTemplate {
  final int id;
  final String name;
  final String description;
  final bool isActive;

  const ApprovalTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.isActive,
  });

  factory ApprovalTemplate.fromJson(Map<String, dynamic> json) {
    return ApprovalTemplate(
      id: json['id'] ?? json['Id'] ?? json['ID'] ?? 0,
      name: json['name'] ?? json['Name'] ?? json['templateName'] ?? '',
      description:
          json['description'] ?? json['Description'] ?? json['desc'] ?? '',
      isActive:
          json['isActive'] ??
          json['IsActive'] ??
          json['active'] ??
          json['status'] == 'active' ??
          false,
    );
  }

  /// Helper: converts this model to a plain Map for passing to TemplateFormPage
  Map<String, dynamic> toFormMap() => {
    'id': id,
    'name': name,
    'description': description,
    'isActive': isActive,
    'periodType': 'By Month',
    'condition': 'Less or Equal',
    'value': 1,
  };
}

class ApprovalStageModel {
  final int id;
  final String name;
  final String description;
  final bool isActive;

  const ApprovalStageModel({
    required this.id,
    required this.name,
    required this.description,
    required this.isActive,
  });

  factory ApprovalStageModel.fromJson(Map<String, dynamic> json) {
    return ApprovalStageModel(
      id: json['id'] ?? json['Id'] ?? json['ID'] ?? 0,
      name: json['name'] ?? json['Name'] ?? json['stageName'] ?? '',
      description:
          json['description'] ?? json['Description'] ?? json['desc'] ?? '',
      isActive: json['isActive'] ?? json['IsActive'] ?? json['active'] ?? true,
    );
  }

  // Helper: converts this model to a plain Map for passing to UpdateStagePage
  Map<String, dynamic> toFormMap() => {
    'id': id,
    'name': name,
    'description': description,
    'isActive': isActive,
  };
}

// ─── Page ─────────────────────────────────────────────────────────────────────

class ApprovalHierarchyPage extends StatefulWidget {
  const ApprovalHierarchyPage({super.key});

  @override
  State<ApprovalHierarchyPage> createState() => _ApprovalHierarchyPageState();
}

class _ApprovalHierarchyPageState extends State<ApprovalHierarchyPage> {
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave/api';
  static const Color _primary = Color(0xFF1565C0);

  int _selectedTab = 0;
  String _searchQuery = '';
  bool _isLoading = true;
  String? _error;

  int _currentPage = 1;
  final int _itemsPerPage = 5;

  final TextEditingController _searchController = TextEditingController();

  List<ApprovalTemplate> _templates = [];
  List<ApprovalStageModel> _stages = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final templates = await _fetchTemplates();
      final stages = await _fetchStages();
      setState(() {
        _templates = templates;
        _stages = stages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load approval data. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<List<ApprovalTemplate>> _fetchTemplates() async {
    try {
      final token = await AuthService.getToken();
      final headers = {
        'Authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      };
      final response = await http
          .get(Uri.parse('$_baseUrl/Get_AppTamplate'), headers: headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> list = [];
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map) {
          list =
              decoded['data'] ??
              decoded['Data'] ??
              decoded['result'] ??
              decoded['items'] ??
              decoded['templates'] ??
              [];
        }
        if (list.isEmpty) return _getMockTemplates();
        return list.map((j) => ApprovalTemplate.fromJson(j)).toList();
      }
      return _getMockTemplates();
    } catch (_) {
      return _getMockTemplates();
    }
  }

  Future<List<ApprovalStageModel>> _fetchStages() async {
    try {
      final token = await AuthService.getToken();
      final headers = {
        'Authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      };
      final response = await http
          .get(Uri.parse('$_baseUrl/AppStages/stages'), headers: headers)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> list = [];
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map) {
          list =
              decoded['data'] ??
              decoded['Data'] ??
              decoded['result'] ??
              decoded['items'] ??
              decoded['stages'] ??
              [];
        }
        if (list.isEmpty) return _getMockStages();
        return list.map((j) => ApprovalStageModel.fromJson(j)).toList();
      }
      return _getMockStages();
    } catch (_) {
      return _getMockStages();
    }
  }

  List<ApprovalTemplate> _getMockTemplates() => const [
    ApprovalTemplate(
      id: 1,
      name: 'Developer(1 Day)',
      description: 'Developer(Less or Equal 1 Day)',
      isActive: true,
    ),
    ApprovalTemplate(
      id: 2,
      name: 'Developer(Over 1 Day)',
      description: 'Developer(Over 1 Day)',
      isActive: true,
    ),
    ApprovalTemplate(
      id: 3,
      name: 'Consultant(1 Day)',
      description: 'Consultant(Less or equal 1 Day)',
      isActive: true,
    ),
    ApprovalTemplate(
      id: 4,
      name: 'Consultant(Over 1 Day)',
      description: 'Consultant(Over 1 Day)',
      isActive: true,
    ),
    ApprovalTemplate(
      id: 5,
      name: 'Head of Developer/Consultant',
      description: 'Head of Developer and Consultant',
      isActive: true,
    ),
    ApprovalTemplate(
      id: 6,
      name: 'Senior Developer(1 Day)',
      description: 'Senior Developer(Less or Equal 1 Day)',
      isActive: true,
    ),
    ApprovalTemplate(
      id: 7,
      name: 'Senior Developer(Over 1 Day)',
      description: 'Senior Developer(Over 1 Day)',
      isActive: true,
    ),
  ];

  List<ApprovalStageModel> _getMockStages() => const [
    ApprovalStageModel(
      id: 1,
      name: 'Head of Developer',
      description: 'Head of Developer',
      isActive: true,
    ),
    ApprovalStageModel(
      id: 2,
      name: 'Head of Consultant',
      description: 'Head of Consultant',
      isActive: true,
    ),
    ApprovalStageModel(
      id: 3,
      name: 'Manager',
      description: 'Manager',
      isActive: true,
    ),
    ApprovalStageModel(
      id: 4,
      name: 'Senior Developer',
      description: 'Senior Developer',
      isActive: true,
    ),
  ];

  Future<void> _refreshData() async => _fetchData();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Filtering / pagination ─────────────────────────────────────────────────

  List<ApprovalTemplate> get _filteredTemplates => _templates
      .where(
        (t) =>
            t.name.toLowerCase().contains(_searchQuery) ||
            t.description.toLowerCase().contains(_searchQuery),
      )
      .toList();

  List<ApprovalStageModel> get _filteredStages => _stages
      .where(
        (s) =>
            s.name.toLowerCase().contains(_searchQuery) ||
            s.description.toLowerCase().contains(_searchQuery),
      )
      .toList();

  int get _totalItems =>
      _selectedTab == 0 ? _filteredTemplates.length : _filteredStages.length;

  int get _totalPages =>
      _totalItems == 0 ? 1 : (_totalItems / _itemsPerPage).ceil();

  List<ApprovalTemplate> get _paginatedTemplates {
    if (_filteredTemplates.isEmpty) return [];
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredTemplates.sublist(
      start,
      end > _filteredTemplates.length ? _filteredTemplates.length : end,
    );
  }

  List<ApprovalStageModel> get _paginatedStages {
    if (_filteredStages.isEmpty) return [];
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    return _filteredStages.sublist(
      start,
      end > _filteredStages.length ? _filteredStages.length : end,
    );
  }

  // ── Event handlers ────────────────────────────────────────────────────────

  void _onSearch(String v) {
    setState(() {
      _searchQuery = v.toLowerCase();
      _currentPage = 1;
    });
  }

  void _onTabChange(int tab) {
    setState(() {
      _selectedTab = tab;
      _searchQuery = '';
      _searchController.clear();
      _currentPage = 1;
    });
  }

  void _onEdit(int id) {
    if (_selectedTab == 0) {
      final template = _templates.firstWhere(
        (t) => t.id == id,
        orElse: () =>
            ApprovalTemplate(id: id, name: '', description: '', isActive: true),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              UpdateTemplatePage(existingTemplate: template.toFormMap()),
        ),
      ).then((_) => _fetchData());
    } else {
      // FIXED: Safely retrieves the selected stage details and routes cleanly to UpdateStagePage
      final stage = _stages.firstWhere(
        (s) => s.id == id,
        orElse: () => ApprovalStageModel(
          id: id,
          name: '',
          description: '',
          isActive: true,
        ),
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UpdateStagePage(existingStage: stage.toFormMap()),
        ),
      ).then((_) => _fetchData());
    }
  }

  void _onDelete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Delete'),
        content: Text(
          'Delete ${_selectedTab == 0 ? 'template' : 'stage'} #$id?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete #$id - API integration pending')),
      );
    }
  }

  void _onAdd() {
    if (_selectedTab == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreateTemplatePage()),
      ).then((_) => _fetchData());
    } else {
      // FIXED: Routes cleanly to CreateStagePage and refreshes data on return
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreateStagePage()),
      ).then((_) => _fetchData());
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'APPROVAL HIERARCHY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ],
      child: SafeArea(
        top: false,
        bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: _TabSwitcher(
                    selected: _selectedTab,
                    onChanged: _onTabChange,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(10),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearch,
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade400,
                              ),
                              border: InputBorder.none,
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey.shade400,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: _onAdd,
                        child: Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withAlpha(70),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.add_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _selectedTab == 0 ? 'template' : 'stage',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading data...'),
          ],
        ),
      );
    }

    if (_error != null && _templates.isEmpty && _stages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refreshData,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final bool hasData = _selectedTab == 0
        ? _filteredTemplates.isNotEmpty
        : _filteredStages.isNotEmpty;

    if (!hasData) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty
                  ? 'No ${_selectedTab == 0 ? "templates" : "stages"} found'
                  : 'No matching results',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshData,
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 2),
              itemCount: _selectedTab == 0
                  ? _paginatedTemplates.length
                  : _paginatedStages.length,
              itemBuilder: (context, index) {
                if (_selectedTab == 0) {
                  return _TemplateCard(
                    template: _paginatedTemplates[index],
                    onEdit: _onEdit,
                    onDelete: _onDelete,
                  );
                }
                return _StageCard(
                  stage: _paginatedStages[index],
                  onEdit: _onEdit,
                  onDelete: _onDelete,
                );
              },
            ),
          ),
        ),
        if (_totalItems > _itemsPerPage)
          PaginationWidget(
            currentPage: _currentPage,
            totalPages: _totalPages,
            onNext: () {
              if (_currentPage < _totalPages) {
                setState(() => _currentPage++);
              }
            },
            onPrev: () {
              if (_currentPage > 1) {
                setState(() => _currentPage--);
              }
            },
          ),
      ],
    );
  }
}

// ─── Tab Switcher ─────────────────────────────────────────────────────────────

class _TabSwitcher extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _TabSwitcher({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF2F8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [_tab(0, 'Templates'), _tab(1, 'Stages')]),
    );
  }

  Widget _tab(int index, String label) {
    final isActive = selected == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isActive
                    ? const Color(0xFF1565C0)
                    : const Color(0xFF8D96A8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── template Card ────────────────────────────────────────────────────────────

class _TemplateCard extends StatelessWidget {
  final ApprovalTemplate template;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  const _TemplateCard({
    required this.template,
    required this.onEdit,
    required this.onDelete,
  });

  static const Color _primary = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(51),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${template.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: _primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  template.description,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: template.isActive
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        template.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: template.isActive
                              ? const Color(0xFF43A047)
                              : const Color(0xFFE53935),
                        ),
                      ),
                    ),
                    const Spacer(),
                    _ActionBtn(
                      icon: Icons.edit_outlined,
                      color: _primary,
                      onTap: () => onEdit(template.id),
                    ),
                    const SizedBox(width: 8),
                    _ActionBtn(
                      icon: Icons.delete_outline,
                      color: const Color(0xFFE53935),
                      onTap: () => onDelete(template.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── stage Card ───────────────────────────────────────────────────────────────

class _StageCard extends StatelessWidget {
  final ApprovalStageModel stage;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  const _StageCard({
    required this.stage,
    required this.onEdit,
    required this.onDelete,
  });

  static const Color _primary = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(51),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${stage.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: _primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stage.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stage.description,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: stage.isActive
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        stage.isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: stage.isActive
                              ? const Color(0xFF43A047)
                              : const Color(0xFFE53935),
                        ),
                      ),
                    ),
                    const Spacer(),
                    _ActionBtn(
                      icon: Icons.edit_outlined,
                      color: _primary,
                      onTap: () => onEdit(stage.id),
                    ),
                    const SizedBox(width: 8),
                    _ActionBtn(
                      icon: Icons.delete_outline,
                      color: const Color(0xFFE53935),
                      onTap: () => onDelete(stage.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Action Button ────────────────────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withAlpha(70)),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
