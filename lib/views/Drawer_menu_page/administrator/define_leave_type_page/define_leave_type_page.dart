import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart';

class DefineLeaveTypePage extends StatefulWidget {
  const DefineLeaveTypePage({super.key});

  @override
  State<DefineLeaveTypePage> createState() => _DefineLeaveTypePageState();
}

class _DefineLeaveTypePageState extends State<DefineLeaveTypePage> {
  int currentPage = 1;
  int totalPages = 10;

  List<Map<String, dynamic>> leaveTypes = [
    {
      'id': '1',
      'code': 'ANL',
      'name': 'Annual Leave',
      'allowance': '18',
      'active': 'Yes',
      'createDate': '06-Dec-2024',
    },
    {
      'id': '2',
      'code': 'SCK',
      'name': 'Sick Leave',
      'allowance': '12',
      'active': 'No',
      'createDate': '06-Dec-2024',
    },
  ];

  final codeCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final allowCtrl = TextEditingController();
  String selectedStatus = "Yes";

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE TYPES',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 22),
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const HomePage())),
        ),
      ],
      child: Column(
        children: [
          _buildHeaderSection(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: leaveTypes.length,
              itemBuilder: (context, index) => _buildLeaveCard(index),
            ),
          ),
          _buildPagination(),
        ],
      ),
    );
  }

  /// HEADER WITH SEARCH AND NEW BUTTON
  Widget _buildHeaderSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1), blurRadius: 10)
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search leave types...',
                  hintStyle:
                  TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon:
                  const Icon(Icons.search, color: Color(0xFF1A73E8)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A73E8),
              foregroundColor: Colors.white,
              elevation: 6,
              shadowColor: Colors.black.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            onPressed: () => _showFormDialog(),
            child: const Text("NEW",
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  /// CARD UI
  Widget _buildLeaveCard(int index) {
    final item = leaveTypes[index];
    final bool isActive = item['active'] == "Yes";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(item['name'],
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFF2D3436))),
            subtitle: Text("Code: ${item['code']}",
                style: const TextStyle(fontSize: 12)),
            trailing: _statusBadge(isActive),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoColumn("ALLOWANCE", "${item['allowance']} Days"),
                _infoColumn("CREATED", item['createDate']),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.blue, size: 20),
                      onPressed: () => _showFormDialog(index: index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.red, size: 20),
                      onPressed: () => _delete(index),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  /// MODAL BOTTOM SHEET FOR ADDING/EDITING
  void _showFormDialog({int? index}) {
    bool isEdit = index != null;
    if (isEdit) {
      codeCtrl.text = leaveTypes[index]['code'];
      nameCtrl.text = leaveTypes[index]['name'];
      allowCtrl.text = leaveTypes[index]['allowance'];
      selectedStatus = leaveTypes[index]['active'];
    } else {
      codeCtrl.clear();
      nameCtrl.clear();
      allowCtrl.clear();
      selectedStatus = "Yes";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEdit ? "Update Leave Type" : "Create Leave Type",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _textField(codeCtrl, "Code", Icons.code),
              const SizedBox(height: 12),
              _textField(nameCtrl, "Description", Icons.description),
              const SizedBox(height: 12),
              _textField(allowCtrl, "Allowance Days", Icons.event_available,
                  isNum: true),
              const SizedBox(height: 16),
              const Text("Status",
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _statusOption(setModalState, "Yes", "Active", Colors.green),
                  const SizedBox(width: 12),
                  _statusOption(setModalState, "No", "Inactive", Colors.red),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A73E8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    setState(() {
                      if (isEdit) {
                        leaveTypes[index]['code'] = codeCtrl.text;
                        leaveTypes[index]['name'] = nameCtrl.text;
                        leaveTypes[index]['allowance'] = allowCtrl.text;
                        leaveTypes[index]['active'] = selectedStatus;
                      } else {
                        leaveTypes.insert(0, {
                          'id': '${leaveTypes.length + 1}',
                          'code': codeCtrl.text,
                          'name': nameCtrl.text,
                          'allowance': allowCtrl.text,
                          'active': selectedStatus,
                          'createDate': '30-Apr-2026',
                        });
                      }
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("SAVE",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// PAGINATION
  Widget _buildPagination() {
    return PaginationWidget(
      currentPage: currentPage,
      totalPages: totalPages,
      onPrev: currentPage > 1
          ? () => setState(() => currentPage--)
          : null,
      onNext: currentPage < totalPages
          ? () => setState(() => currentPage++)
          : null,
      onPageTap: (page) => setState(() => currentPage = page),
    );
  }

  /// HELPER WIDGETS
  Widget _statusOption(
      StateSetter setModalState, String value, String label, Color color) {
    bool isSelected = selectedStatus == value;
    return Expanded(
      child: InkWell(
        onTap: () => setModalState(() => selectedStatus = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border:
            Border.all(color: isSelected ? color : Colors.grey.shade300),
          ),
          child: Center(
            child: Text(label,
                style: TextStyle(
                  color: isSelected ? color : Colors.grey,
                  fontWeight: FontWeight.bold,
                )),
          ),
        ),
      ),
    );
  }

  Widget _textField(TextEditingController c, String label, IconData icon,
      {bool isNum = false}) {
    return TextField(
      controller: c,
      keyboardType: isNum ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _statusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(isActive ? "ACTIVE" : "INACTIVE",
          style: TextStyle(
              color: isActive ? Colors.green : Colors.red,
              fontSize: 10,
              fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 9,
                color: Colors.grey,
                fontWeight: FontWeight.bold)),
        Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }

  void _delete(int index) {
    setState(() => leaveTypes.removeAt(index));
  }
}