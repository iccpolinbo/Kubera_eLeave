import 'package:flutter/material.dart';
import '../../../../../body/views/body_screen.dart';

class CreateStagePage extends StatefulWidget {
  const CreateStagePage({super.key});

  @override
  State<CreateStagePage> createState() => _CreateStagePageState();
}

class _CreateStagePageState extends State<CreateStagePage> {
  static const Color _primaryColor = Color(0xFF1565C0);
  static const Color _accentColor = Color(0xFF1A73E8);

  final TextEditingController _stageNameCtrl = TextEditingController();
  final TextEditingController _descriptionCtrl = TextEditingController();
  final TextEditingController _approvalsCtrl = TextEditingController();

  // Dynamic state list tracking added values
  final List<Map<String, String>> _approvers = [];
  final List<String> _acknowledgers = [];
  String _status = 'Active';

  @override
  void dispose() {
    _stageNameCtrl.dispose();
    _descriptionCtrl.dispose();
    _approvalsCtrl.dispose();
    super.dispose();
  }

  void _addApproverRow() {
    setState(() {
      _approvers.add({
        'name': 'Select Approver...',
        'position': 'Assign Position...'
      });
    });
  }

  void _removeApproverRow(int index) {
    setState(() {
      _approvers.removeAt(index);
    });
  }

  void _addAcknowledger() {
    setState(() {
      _acknowledgers.add('New Selected Acknowledger');
    });
  }

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'NEW STAGE',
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
        onPressed: () => Navigator.of(context).pop(),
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
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Form Input Fields ──
                        _buildLabel('Stage Name'),
                        _buildTextField(
                          controller: _stageNameCtrl,
                          hint: 'Enter stage name',
                        ),
                        const SizedBox(height: 16),

                        _buildLabel('Description'),
                        _buildTextField(
                          controller: _descriptionCtrl,
                          hint: 'Enter description detail',
                          maxLines: 4,
                        ),
                        const SizedBox(height: 16),

                        _buildLabel('Approvals Required'),
                        _buildTextField(
                          controller: _approvalsCtrl,
                          hint: 'Enter number',
                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 24),
                        const Divider(height: 1, color: Color(0xFFEFF2F8)),
                        const SizedBox(height: 20),

                        // ── Approval Section (Converted Web Table to Cards) ──
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Approval By',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A1A2E)),
                            ),
                            _buildActionPill(
                              label: 'Add Row',
                              icon: Icons.add_rounded,
                              color: Colors.green,
                              onTap: _addApproverRow,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        if (_approvers.isEmpty)
                          _buildEmptyStatePlaceholder('No data available')
                        else
                          ..._approvers.asMap().entries.map((entry) => _buildApproverCard(
                            index: entry.key + 1,
                            name: entry.value['name']!,
                            position: entry.value['position']!,
                            onDelete: () => _removeApproverRow(entry.key),
                          )),

                        const SizedBox(height: 24),
                        const Divider(height: 1, color: Color(0xFFEFF2F8)),
                        const SizedBox(height: 20),

                        // ── Acknowledge Section ──
                        const Text(
                          'Acknowledge By',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A1A2E)),
                        ),
                        const SizedBox(height: 10),
                        _buildDropdownSelectorField('Select an acknowledge'),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: _buildActionPill(
                            label: 'Add Acknowledge',
                            icon: Icons.add_rounded,
                            color: _accentColor,
                            onTap: _addAcknowledger,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildLabel('Selected Acknowledge'),
                        if (_acknowledgers.isEmpty)
                          _buildEmptyStatePlaceholder('No acknowledge selected')
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _acknowledgers.map((ack) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                                    const SizedBox(width: 8),
                                    Text(ack, style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E))),
                                  ],
                                ),
                              )).toList(),
                            ),
                          ),

                        const SizedBox(height: 24),
                        const Divider(height: 1, color: Color(0xFFEFF2F8)),
                        const SizedBox(height: 20),

                        // ── Status Selection ──
                        const Text(
                          'Status',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1A1A2E)),
                        ),
                        const SizedBox(height: 4),
                        _buildStatusRadioRow('Active'),
                        _buildStatusRadioRow('Inactive'),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // ── Persistent Layout Button Footer ──
                _buildFooterButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Atom Custom Input Component Modifiers ──────────────────────────────────
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 2),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black54),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade200)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade200)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _accentColor, width: 1.5)),
        ),
      ),
    );
  }

  Widget _buildDropdownSelectorField(String placeholder) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(placeholder, style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
          Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey.shade500, size: 20),
        ],
      ),
    );
  }

  // ── Dynamic List Component Items ──────────────────────────────────
  Widget _buildEmptyStatePlaceholder(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline_rounded, color: Colors.grey.shade300, size: 28),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildApproverCard({
    required int index,
    required String name,
    required String position,
    required VoidCallback onDelete,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _primaryColor.withAlpha(20),
            child: Text(
              '$index',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _primaryColor),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                const SizedBox(height: 2),
                Text(position, style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  Widget _buildActionPill({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRadioRow(String title) {
    final isSelected = _status == title;
    return InkWell(
      onTap: () => setState(() => _status = title),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Radio<String>(
              value: title,
              groupValue: _status,
              activeColor: _primaryColor,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (val) {
                if (val != null) setState(() => _status = val);
              },
            ),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFF1A1A2E) : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                // Submit handler execution context
              },
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: _accentColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: _accentColor.withAlpha(60),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                side: BorderSide(color: Colors.grey.shade300),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}