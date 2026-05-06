import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/alert/alert.dart';

class ExpenseClaimRequestPage extends StatefulWidget {
  const ExpenseClaimRequestPage({super.key});

  @override
  State<ExpenseClaimRequestPage> createState() => _ExpenseClaimRequestPageState();
}

class _ExpenseClaimRequestPageState extends State<ExpenseClaimRequestPage> {
  static const Color primaryBlue = Color(0xFF29ABE2);

  String selectedCurrency = "US Dollar";
  String selectedTaxStatus = "None";
  String? selectedExpenseType;

  DateTime requestDate = DateTime.now();
  DateTime? expenseDate;
  String? _fileName;

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker(); // Reusable picker instance

  @override
  void initState() {
    super.initState();
    // ✅ Check for data if the app was killed while the camera was open
    _retrieveLostData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // --- FIX: RECOVER DATA AFTER APP TERMINATION ---
  Future<void> _retrieveLostData() async {
    final LostDataResponse response = await _picker.retrieveLostData();

    if (response.isEmpty) return;

    if (response.file != null) {
      if (!mounted) return;

      setState(() {
        _fileName = response.file!.name;
      });
    } else {
      debugPrint("Lost data exception: ${response.exception}");
    }
  }

  // --- ATTACHMENT SOURCE SELECTION ---
  void _showAttachmentSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                "Select Attachment Source",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: primaryBlue),
              title: const Text("Take Photo"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: primaryBlue),
              title: const Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file_outlined, color: primaryBlue),
              title: const Text("Choose Document (PDF/Docs)"),
              onTap: () {
                Navigator.pop(context);
                _pickFile();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    await Future.delayed(const Duration(milliseconds: 150));

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 1024,
      );

      if (!mounted) return;

      if (image != null) {
        setState(() {
          _fileName = image.name;
        });
      } else {
        // Recover lost data
        _retrieveLostData();
      }

    } catch (e) {
      debugPrint("Picker Error: $e");
    }
  }

  Future<void> _pickFile() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.any,
      );

      if (!mounted) return;

      if (result != null && result.files.single.name.isNotEmpty) {
        setState(() {
          _fileName = result.files.single.name;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not open file picker: $e")),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isRequestDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isRequestDate ? requestDate : (expenseDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: primaryBlue)),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isRequestDate ? requestDate = picked : expenseDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text('EXPENSE CLAIM - REQUEST',
            style: TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w600)),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
                (route) => false,
          ),
        ),
      ],
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: _cardDecoration,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildEmployeeSection(),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(child: _buildDateField("Request Date", DateFormat('dd-MMM-yyyy').format(requestDate), () => _selectDate(context, true))),
                        const SizedBox(width: 14),
                        Expanded(child: _buildDateField("Expense Date", expenseDate == null ? "Select Date" : DateFormat('dd-MMM-yyyy').format(expenseDate!), () => _selectDate(context, false))),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildLabel("Expense Type"),
                    const SizedBox(height: 8),
                    _buildExpenseTypeDropdown(),
                    const SizedBox(height: 24),
                    _buildLabel("Currency"),
                    const SizedBox(height: 8),
                    _buildImageStyleToggle(options: ["US Dollar", "Cambodia Riel"], selected: selectedCurrency, onChanged: (val) => setState(() => selectedCurrency = val)),
                    const SizedBox(height: 24),
                    _buildLabel("Tax Status"),
                    const SizedBox(height: 8),
                    _buildImageStyleToggle(options: ["None", "VAT"], selected: selectedTaxStatus, onChanged: (val) => setState(() => selectedTaxStatus = val)),
                    const SizedBox(height: 24),
                    _buildLabel("Total Amount"),
                    const SizedBox(height: 8),
                    _buildAmountField(),
                    const SizedBox(height: 24),
                    _buildLabel("Description"),
                    const SizedBox(height: 8),
                    _buildDescriptionField(),
                    const SizedBox(height: 24),
                    _buildLabel("Attachment (Required for claims)"),
                    const SizedBox(height: 8),
                    _buildAttachmentField(),
                    const SizedBox(height: 32),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentField() {
    return InkWell(
      onTap: _showAttachmentSourceSheet,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 50,
        decoration: _inputDecoration(),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            const Icon(Icons.camera_enhance_outlined, color: primaryBlue, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _fileName ?? "Choose file or take photo",
                style: TextStyle(
                  color: _fileName == null ? Colors.black38 : Colors.black87,
                  fontSize: 14,
                  fontWeight: _fileName == null ? FontWeight.normal : FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (_fileName != null)
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.cancel, color: Colors.red, size: 18),
                onPressed: () => setState(() => _fileName = null),
              )
            else
              const Text("Browse", style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // --- UI Helpers ---
  Widget _buildDateField(String label, String value, VoidCallback onTap) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildLabel(label),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: _inputDecoration(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            const Icon(Icons.calendar_month_outlined, size: 16, color: primaryBlue),
            const SizedBox(width: 8),
            Text(value, style: TextStyle(color: value == "Select Date" ? Colors.black38 : Colors.black87, fontSize: 13)),
          ]),
        ),
      ),
    ]);
  }

  Widget _buildLabel(String text) => Text(text, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.blueGrey[800]));

  Widget _buildEmployeeSection() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.03), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.blue.withOpacity(0.1))),
    child: Row(children: [
      const CircleAvatar(radius: 18, backgroundColor: primaryBlue, child: Icon(Icons.person, color: Colors.white, size: 20)),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("Employee Name", style: TextStyle(fontSize: 11, color: Colors.grey)),
        Text("Bo Polin", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ]),
    ]),
  );

  Widget _buildExpenseTypeDropdown() => Container(
    height: 48,
    decoration: _inputDecoration(),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        isExpanded: true,
        hint: const Text("Select Expense Type", style: TextStyle(fontSize: 14)),
        value: selectedExpenseType,
        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
        items: ["Travel", "Meal", "Transportation", "Others"].map((v) => DropdownMenuItem(value: v, child: Text(v, style: const TextStyle(fontSize: 14)))).toList(),
        onChanged: (val) => setState(() => selectedExpenseType = val),
      ),
    ),
  );

  Widget _buildImageStyleToggle({required List<String> options, required String selected, required Function(String) onChanged}) => Row(
    children: options.map((option) {
      final isSelected = option == selected;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(option),
          child: Container(
            height: 42,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE0F0FF) : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isSelected ? primaryBlue : Colors.grey.shade300, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(option, style: TextStyle(color: isSelected ? primaryBlue : Colors.black54, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
          ),
        ),
      );
    }).toList(),
  );

  Widget _buildAmountField() => Container(
    height: 48,
    decoration: _inputDecoration(),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Row(children: [
      Text(selectedCurrency == "US Dollar" ? "USD" : "KHR", style: const TextStyle(fontWeight: FontWeight.bold, color: primaryBlue)),
      const VerticalDivider(indent: 10, endIndent: 10, width: 24),
      Expanded(child: TextField(controller: _amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(border: InputBorder.none, hintText: "0.00"))),
    ]),
  );

  Widget _buildDescriptionField() => Container(
    decoration: _inputDecoration(),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: TextField(controller: _descriptionController, maxLines: 3, decoration: const InputDecoration(border: InputBorder.none, hintText: "Enter description...")),
  );

  Widget _buildSubmitButton() => Container(
    width: double.infinity,
    height: 54,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      gradient: const LinearGradient(colors: [primaryBlue, Color(0xFF1E88E5)]),
      boxShadow: [BoxShadow(color: primaryBlue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
    ),
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () {
        AppAlert.show(
          context,
          type: AlertType.success,
          message: 'Your expense claim has been submitted successfully.',
        );
      },
      child: const Text(
        "SUBMIT REQUEST",
        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    ),
  );

  final BoxDecoration _cardDecoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))]
  );

  BoxDecoration _inputDecoration() => BoxDecoration(
      color: const Color(0xFFFBFBFB),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFEEEEEE))
  );
}