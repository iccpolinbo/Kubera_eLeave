import 'package:flutter/material.dart';

import '../../../../../body/views/body_screen.dart';



class CreateTemplatePage extends StatefulWidget {
  const CreateTemplatePage({super.key});

  @override
  State<CreateTemplatePage> createState() => _CreateTemplatePageState();
}

class _CreateTemplatePageState extends State<CreateTemplatePage>
    with SingleTickerProviderStateMixin {
  static const Color _primary = Color(0xFF1565C0);
  static const Color _accent  = Color(0xFF1976D2);
  static const Color _danger  = Color(0xFFE53935);
  static const Color _success = Color(0xFF43A047);

  late final TextEditingController _nameCtrl  = TextEditingController();
  late final TextEditingController _descCtrl  = TextEditingController();
  late final TextEditingController _valueCtrl = TextEditingController(text: '0');
  late AnimationController _animCtrl;
  late Animation<double> _fadeIn;

  String _periodType   = 'By Month';
  String _condition    = 'Less or Equal';
  bool   _statusActive = true;

  final List<String> _periodTypes = ['By Month', 'By Day', 'By Year'];
  final List<String> _conditions  = [
    'Less or Equal', 'Greater or Equal', 'Equal', 'Less Than', 'Greater Than',
  ];

  List<RequesterRow>  _requesters      = [];
  List<SelectedStage> _selectedStages  = [];
  List<ApprovalStage> _availableStages = [];
  ApprovalStage?      _stageDropdownValue;
  bool _isSaving      = false;
  bool _loadingStages = false;

  final List<String> _mockEmployees = [
    'Bun Chanthy','Kdaing Doeun','Sao Channa','Mom Meng Chhalya','Phan Ly',
    'Sothea Vichhal','Yoeung Chanpenhvong','Tan Sophary','Liong Lyheang',
    'Som Chanvattanak','Rith Vantha','San Sovandara','Hong Lyheng',
    'Sroaum Saren','Phearak Guekhor','Ream Borey','Bo Polin','Ron Bunlong',
  ];
  final List<String> _mockPositions = [
    'Developer','Senior Developer','Consultant','Senior Consultant',
    'Manager','Head of Developer','Head of Consultant','HR','Admin',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _fadeIn   = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    _loadAvailableStages();
  }

  Future<void> _loadAvailableStages() async {
    setState(() => _loadingStages = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _availableStages = const [
        ApprovalStage(id: 1, name: 'Head of Developer',   description: 'Head of Developer',   isActive: true),
        ApprovalStage(id: 2, name: 'Head of Consultant',  description: 'Head of Consultant',  isActive: true),
        ApprovalStage(id: 3, name: 'Manager',             description: 'Manager',             isActive: true),
        ApprovalStage(id: 4, name: 'Senior Developer',    description: 'Senior Developer',    isActive: true),
      ];
      _loadingStages = false;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _valueCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _addRequesterRow() => setState(() => _requesters.add(RequesterRow(rowNumber: _requesters.length + 1)));

  void _removeRequester(int index) {
    setState(() {
      _requesters.removeAt(index);
      for (int i = 0; i < _requesters.length; i++) _requesters[i].rowNumber = i + 1;
    });
  }

  void _addStage() {
    if (_stageDropdownValue == null) return;
    if (_selectedStages.any((s) => s.stage.id == _stageDropdownValue!.id)) {
      _showSnack('stage already added', isError: true); return;
    }
    setState(() {
      _selectedStages.add(SelectedStage(stageOrder: _selectedStages.length + 1, stage: _stageDropdownValue!));
      _stageDropdownValue = null;
    });
  }

  void _removeStage(int index) {
    setState(() {
      _selectedStages.removeAt(index);
      for (int i = 0; i < _selectedStages.length; i++) {
        _selectedStages[i] = SelectedStage(stageOrder: i + 1, stage: _selectedStages[i].stage);
      }
    });
  }

  Future<void> _onSave() async {
    if (_nameCtrl.text.trim().isEmpty) { _showSnack('template Name is required', isError: true); return; }
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isSaving = false);
    if (mounted) { _showSnack('template created!'); Navigator.pop(context); }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? _danger : _success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Center(
        child: Text('NEW TEMPLATE', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 22),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ],
      child: FadeTransition(
        opacity: _fadeIn,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoCard(),
              const SizedBox(height: 16),
              _buildPeriodCard(),
              const SizedBox(height: 16),
              _buildRequestersCard(),
              const SizedBox(height: 16),
              _buildStagesCard(),
              const SizedBox(height: 16),
              _buildStatusCard(),
              const SizedBox(height: 24),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(children: [
    Container(width: 32, height: 32,
        decoration: BoxDecoration(color: _primary.withAlpha(20), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 17, color: _primary)),
    const SizedBox(width: 10),
    Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E), letterSpacing: 0.2)),
  ]);

  Widget _card({required Widget child}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(18), blurRadius: 10, offset: const Offset(0, 3))]),
    child: child,
  );

  Widget _buildBasicInfoCard() => _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _sectionTitle('Basic Information', Icons.info_outline),
    const SizedBox(height: 16),
    _inputLabel('template Name'), const SizedBox(height: 6),
    _textField(controller: _nameCtrl, hint: 'Enter template name', prefixIcon: Icons.label_outline),
    const SizedBox(height: 14),
    _inputLabel('Description'), const SizedBox(height: 6),
    _textField(controller: _descCtrl, hint: 'Enter description', maxLines: 3, prefixIcon: Icons.description_outlined),
  ]));

  Widget _buildPeriodCard() => _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _sectionTitle('Period & Condition', Icons.date_range_outlined),
    const SizedBox(height: 16),
    _inputLabel('Period Type'), const SizedBox(height: 6),
    _dropdownField(value: _periodType, items: _periodTypes, icon: Icons.calendar_today_outlined, onChanged: (v) => setState(() => _periodType = v!)),
    const SizedBox(height: 14),
    Row(children: [
      Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _inputLabel('Condition'), const SizedBox(height: 6),
        _dropdownField(value: _condition, items: _conditions, icon: Icons.compare_arrows_outlined, onChanged: (v) => setState(() => _condition = v!)),
      ])),
      const SizedBox(width: 12),
      Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _inputLabel('Value'), const SizedBox(height: 6),
        _textField(controller: _valueCtrl, hint: '0', keyboardType: TextInputType.number, prefixIcon: Icons.numbers),
      ])),
    ]),
  ]));

  Widget _buildRequestersCard() => _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      _sectionTitle('Requesters', Icons.group_outlined),
      _smallBtn(label: 'Add Row', icon: Icons.add_circle_outline, color: _primary, onTap: _addRequesterRow),
    ]),
    const SizedBox(height: 14),
    Container(
      decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      child: const Row(children: [
        SizedBox(width: 32, child: Text('#', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
        Expanded(flex: 5, child: Text('Requester', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
        SizedBox(width: 8),
        Expanded(flex: 4, child: Text('Position', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
        SizedBox(width: 8),
        SizedBox(width: 34, child: Text('Del', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
      ]),
    ),
    const SizedBox(height: 4),
    if (_requesters.isEmpty)
      Padding(padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(child: Text('No data available', style: TextStyle(color: Colors.grey.shade400, fontSize: 13, fontStyle: FontStyle.italic))))
    else
      ...List.generate(_requesters.length, (i) => _buildRequesterRow(i)),
  ]));

  Widget _buildRequesterRow(int index) {
    final row = _requesters[index];
    final isEven = index % 2 == 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(color: isEven ? Colors.grey.shade50 : Colors.white, borderRadius: BorderRadius.circular(8)),
      child: Row(children: [
        SizedBox(width: 32, child: Text('${row.rowNumber}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1565C0)))),
        Expanded(flex: 5, child: _compactDropdown(value: row.requesterName, items: _mockEmployees, hint: 'Select...', onChanged: (v) => setState(() => row.requesterName = v))),
        const SizedBox(width: 6),
        Expanded(flex: 4, child: _compactDropdown(value: row.position, items: _mockPositions, hint: 'Position', onChanged: (v) => setState(() => row.position = v))),
        const SizedBox(width: 6),
        GestureDetector(onTap: () => _removeRequester(index),
            child: Container(width: 32, height: 32,
                decoration: BoxDecoration(color: _danger.withAlpha(20), borderRadius: BorderRadius.circular(8), border: Border.all(color: _danger.withAlpha(60))),
                child: Icon(Icons.delete_outline, size: 17, color: _danger))),
      ]),
    );
  }

  Widget _buildStagesCard() => _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _sectionTitle('Approval Stages', Icons.account_tree_outlined),
    const SizedBox(height: 16),
    _inputLabel('stage'), const SizedBox(height: 8),
    Row(children: [
      Expanded(child: _loadingStages
          ? const SizedBox(height: 46, child: Center(child: LinearProgressIndicator()))
          : _dropdownField(
          value: _stageDropdownValue?.name,
          items: _availableStages.map((s) => s.name).toList(),
          hint: 'Select a stage', icon: Icons.playlist_add_check,
          onChanged: (v) => setState(() => _stageDropdownValue = _availableStages.firstWhere((s) => s.name == v)))),
      const SizedBox(width: 10),
      _smallBtn(label: 'Add stage', icon: Icons.add_circle_outline, color: _primary, onTap: _addStage),
    ]),
    const SizedBox(height: 14),
    _inputLabel('Selected Stages'), const SizedBox(height: 8),
    Container(
      width: double.infinity, constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
      padding: const EdgeInsets.all(8),
      child: _selectedStages.isEmpty
          ? Padding(padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text('No stages selected', style: TextStyle(fontSize: 13, color: Colors.grey.shade400, fontStyle: FontStyle.italic)))
          : Column(children: List.generate(_selectedStages.length, (i) {
        final ss = _selectedStages[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: _primary.withAlpha(40))),
          child: Row(children: [
            Container(width: 24, height: 24,
                decoration: BoxDecoration(color: _primary.withAlpha(20), shape: BoxShape.circle),
                child: Center(child: Text('${ss.stageOrder}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _primary)))),
            const SizedBox(width: 10),
            Expanded(child: Text('stage ${ss.stageOrder}: ${ss.stage.name}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E)))),
            GestureDetector(onTap: () => _removeStage(i),
                child: Container(width: 28, height: 28,
                    decoration: BoxDecoration(color: _danger.withAlpha(15), borderRadius: BorderRadius.circular(7), border: Border.all(color: _danger.withAlpha(50))),
                    child: Icon(Icons.close, size: 15, color: _danger))),
          ]),
        );
      })),
    ),
  ]));

  Widget _buildStatusCard() => _card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _sectionTitle('Status', Icons.toggle_on_outlined),
    const SizedBox(height: 14),
    Row(children: [
      _statusOption(true, 'Active', const Color(0xFFE8F5E9), const Color(0xFF43A047)),
      const SizedBox(width: 12),
      _statusOption(false, 'Inactive', const Color(0xFFFFEBEE), const Color(0xFFE53935)),
    ]),
  ]));

  Widget _statusOption(bool value, String label, Color bgColor, Color fgColor) {
    final isSelected = _statusActive == value;
    return GestureDetector(
      onTap: () => setState(() => _statusActive = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
            color: isSelected ? bgColor : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? fgColor : Colors.grey.shade300, width: isSelected ? 1.5 : 1)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 18, height: 18,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: isSelected ? fgColor : Colors.grey.shade400, width: 2)),
              child: isSelected ? Center(child: Container(width: 9, height: 9, decoration: BoxDecoration(shape: BoxShape.circle, color: fgColor))) : null),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? fgColor : Colors.grey.shade500)),
        ]),
      ),
    );
  }

  Widget _buildActionButtons() => Row(children: [
    Expanded(child: OutlinedButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.close, size: 18, color: Color(0xFF606370)),
      label: const Text('Cancel', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF606370))),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), side: const BorderSide(color: Color(0xFFD0D5E0)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    )),
    const SizedBox(width: 12),
    Expanded(flex: 2, child: ElevatedButton.icon(
      onPressed: _isSaving ? null : _onSave,
      icon: _isSaving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.save_outlined, size: 18),
      label: Text(_isSaving ? 'Saving...' : 'Save', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      style: ElevatedButton.styleFrom(backgroundColor: _primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), elevation: 3, shadowColor: _primary.withAlpha(80), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    )),
  ]);

  Widget _smallBtn({required String label, required IconData icon, required Color color, required VoidCallback onTap}) =>
      GestureDetector(onTap: onTap, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: color.withAlpha(15), borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withAlpha(70))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 17, color: color), const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ]),
      ));

  Widget _inputLabel(String label) => Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF444C60)));

  Widget _textField({required TextEditingController controller, required String hint, int maxLines = 1, TextInputType? keyboardType, IconData? prefixIcon}) =>
      Container(
        decoration: BoxDecoration(color: const Color(0xFFF8FAFD), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
        child: TextField(controller: controller, maxLines: maxLines, keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
            decoration: InputDecoration(hintText: hint, hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: Colors.grey.shade400) : null,
                border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12))),
      );

  Widget _dropdownField({required String? value, required List<String> items, required ValueChanged<String?> onChanged, String? hint, IconData? icon}) =>
      Container(height: 46, padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: const Color(0xFFF8FAFD), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
        child: Row(children: [
          if (icon != null) ...[Icon(icon, size: 17, color: Colors.grey.shade400), const SizedBox(width: 8)],
          Expanded(child: DropdownButton<String>(value: value, isExpanded: true, underline: const SizedBox(),
              hint: Text(hint ?? '', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
              icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade500, size: 20),
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E), fontWeight: FontWeight.w500),
              items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 13)))).toList(),
              onChanged: onChanged)),
        ]),
      );

  Widget _compactDropdown({required String? value, required List<String> items, required ValueChanged<String?> onChanged, String hint = 'Select'}) =>
      Container(height: 36, padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
        child: DropdownButton<String>(value: value, isExpanded: true, underline: const SizedBox(),
            hint: Text(hint, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            icon: const Icon(Icons.arrow_drop_down, size: 18, color: Colors.grey),
            style: const TextStyle(fontSize: 12, color: Color(0xFF1A1A2E)),
            items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis))).toList(),
            onChanged: onChanged),
      );
}

// ─── Shared Models ────────────────────────────────────────────────────────────
class ApprovalStage {
  final int id; final String name; final String description; final bool isActive;
  const ApprovalStage({required this.id, required this.name, required this.description, required this.isActive});
  factory ApprovalStage.fromJson(Map<String, dynamic> json) => ApprovalStage(
    id: json['id'] ?? json['Id'] ?? json['ID'] ?? 0,
    name: json['name'] ?? json['Name'] ?? json['stageName'] ?? '',
    description: json['description'] ?? json['Description'] ?? '',
    isActive: json['isActive'] ?? json['IsActive'] ?? true,
  );
}
class RequesterRow { int rowNumber; String? requesterName; String? position; RequesterRow({required this.rowNumber, this.requesterName, this.position}); }
class SelectedStage { final int stageOrder; final ApprovalStage stage; const SelectedStage({required this.stageOrder, required this.stage}); }