import 'package:flutter/material.dart';

import '../../../../../body/views/body_screen.dart';


class UpdateStagePage extends StatefulWidget {
  const UpdateStagePage({super.key, required Map<String, dynamic> existingStage});

  @override
  State<UpdateStagePage> createState() => _UpdateStagePageState();
}

class _UpdateStagePageState extends State<UpdateStagePage> {
  static const Color _primaryColor = Color(0xFF1A73E8);

  final TextEditingController _stageNameCtrl = TextEditingController(text: 'Head of Developer');
  final TextEditingController _descriptionCtrl = TextEditingController(text: 'Head of Developer');
  final TextEditingController _approvalsCtrl = TextEditingController(text: '1');

  // Mock initial data matching your template design
  List<Map<String, String>> _approvers = [
    {'name': 'Soeun Tony', 'position': 'Head of Developer'},
    {'name': 'Hour Vathana', 'position': 'Head of Developer'},
  ];

  List<String> _acknowledgers = [];
  String _status = 'Active';

  @override
  void dispose() {
    _stageNameCtrl.dispose();
    _descriptionCtrl.dispose();
    _approvalsCtrl.dispose();
    super.dispose();
  }

  void _addApprover() {
    setState(() {
      _approvers.add({'name': 'New Approver', 'position': 'Developer'});
    });
  }

  void _removeApprover(int index) {
    setState(() {
      _approvers.removeAt(index);
    });
  }

  void _addAcknowledger() {
    setState(() {
      _acknowledgers.add('Selected Acknowledger Name');
    });
  }

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      // Top Navigation Bar Context
      title: Center(child: Text('UPDATE STAGE')),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onPressed: () {},
        ),
      ],

      // Core Scrollable Contents Layout
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOutlineTextField(label: 'Stage Name', controller: _stageNameCtrl),
            const SizedBox(height: 16),
            _buildOutlineTextField(label: 'Description', controller: _descriptionCtrl, maxLines: 3),
            const SizedBox(height: 16),
            _buildOutlineTextField(label: 'Approvals Required', controller: _approvalsCtrl, keyboardType: TextInputType.number),

            const SizedBox(height: 20),
            const Text('Approval By', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
            const SizedBox(height: 8),

            // Render Card List dynamically
            ..._approvers.asMap().entries.map((entry) => _buildUserCard(
              name: entry.value['name']!,
              subtitle: 'Position: ${entry.value['position']}',
              onDelete: () => _removeApprover(entry.key),
            )),

            _buildDottedAddButton(label: 'Add Approver', icon: Icons.add_circle_outline, onTap: _addApprover),

            const SizedBox(height: 20),
            const Text('Acknowledge', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
            const SizedBox(height: 8),
            _buildDropdownPlaceholder(),
            const SizedBox(height: 12),

            if (_acknowledgers.isEmpty)
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text('No acknowledge selected', style: TextStyle(color: Colors.grey, fontSize: 13)),
              )
            else
              ..._acknowledgers.map((ack) => Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(ack, style: const TextStyle(fontSize: 14)),
              )),

            _buildDottedAddButton(label: 'Add Acknowledge', icon: Icons.add_circle_outline, onTap: _addAcknowledger),

            const SizedBox(height: 20),
            const Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
            _buildStatusRadioTile('Active'),
            _buildStatusRadioTile('Inactive'),

            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // ── Input Fields Customizer ───────────────────────────────────────────────
  Widget _buildOutlineTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _primaryColor, width: 1.5)),
        ),
      ),
    );
  }

  // ── Card layouts for Approvers ────────────────────────────────────────────
  Widget _buildUserCard({required String name, required String subtitle, required VoidCallback onDelete}) {
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade100)),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFFE3F2FD),
              child: Icon(Icons.person, color: _primaryColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  // ── Action Row Pickers ───────────────────────────────────────────────────
  Widget _buildDottedAddButton({required String label, required IconData icon, required VoidCallback onTap}) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: _primaryColor),
      label: Text(label, style: const TextStyle(color: _primaryColor, fontSize: 13, fontWeight: FontWeight.w600)),
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: const BorderSide(color: _primaryColor),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
    );
  }

  Widget _buildDropdownPlaceholder() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Select an acknowledge', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          Icon(Icons.arrow_drop_down, color: Colors.grey.shade600),
        ],
      ),
    );
  }

  // ── Radios and Action Buttons ─────────────────────────────────────────────
  Widget _buildStatusRadioTile(String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: title,
          groupValue: _status,
          activeColor: _primaryColor,
          onChanged: (val) {
            if (val != null) setState(() => _status = val);
          },
        ),
        Text(title, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              // Implementation execution
            },
            icon: const Icon(Icons.save, size: 18),
            label: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: BorderSide(color: Colors.grey.shade300),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 15)),
          ),
        ),
      ],
    );
  }
}