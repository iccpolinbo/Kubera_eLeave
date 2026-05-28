import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../../../../../data/services/auth_service.dart';
import '../../../body/views/body_screen.dart';
import '../../../home/views/home_screen.dart';


class ExpenseClaimPage extends StatefulWidget {
  const ExpenseClaimPage({super.key});

  @override
  State<ExpenseClaimPage> createState() => _ExpenseClaimPageState();
}

class _ExpenseClaimPageState extends State<ExpenseClaimPage> {
  static const Color _primary = Color(0xFF1A73E8);
  static const Color _green = Color(0xFF00897B);
  static const Color _purple = Color(0xFF8E24AA);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  // ── User info ─────────────────────────────────────────────────────────────
  String _empId = '';
  String _empName = '';
  int _createdBy = 0;

  // ── Form state ────────────────────────────────────────────────────────────
  final DateTime _requestDate = DateTime.now();
  DateTime? _expenseDate;
  String? _expenseType;
  String _currency = 'USD';
  String _vatStatus = 'None';
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _attachedFileName;
  File? _attachedFile;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    final data = await AuthService.getUserInfo();
    final token = await AuthService.getToken();

    String empId = '';
    int createdBy = 0;

    if (token != null && token.isNotEmpty) {
      try {
        final parts = token.split('.');
        String payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
        switch (payload.length % 4) {
          case 2: payload += '=='; break;
          case 3: payload += '='; break;
        }
        final decoded = jsonDecode(utf8.decode(base64Decode(payload))) as Map<String, dynamic>;
        empId = decoded['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier']?.toString() ?? '';
        createdBy = int.tryParse(empId) ?? 0;
      } catch (e) {
        debugPrint('JWT decode error: $e');
      }
    }

    if (mounted) {
      setState(() {
        _empId = empId;
        _createdBy = createdBy;
        _empName = data['UserName'] ?? 'Employee';
      });
    }
  }

  Future<void> _submitClaim() async {
    if (_expenseDate == null) {
      _showError('Please select an expense date.');
      return;
    }

    if (_expenseType == null) {
      _showError('Please select an expense type.');
      return;
    }

    if (_amountController.text.trim().isEmpty) {
      _showError('Please enter the total amount.');
      return;
    }

    if (double.tryParse(_amountController.text.trim()) == null) {
      _showError('Please enter a valid amount.');
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      _showError('Please enter a description.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final token = await AuthService.getToken();

      String attachmentBase64 = '';

      // ✅ Convert attachment file to base64
      if (_attachedFile != null) {
        final bytes = await _attachedFile!.readAsBytes();
        attachmentBase64 = base64Encode(bytes);
      }

      final body = {
        "empId": _empId,
        "empName": _empName,
        "expenseDate": _expenseDate!.toUtc().toIso8601String(),
        "expenseType": _expenseType,
        "currency": _currency,
        "totalAmount": double.parse(_amountController.text.trim()),
        "vatStatus": _vatStatus,
        "paymentStatus": "Pending",
        "approvalStatus": "Waiting",
        "description": _descriptionController.text.trim(),

        // ✅ FILE NAME
        "attachment": _attachedFileName ?? "",

        // ✅ REQUIRED FIELD
        "attachmentInfo": attachmentBase64,

        "createdBy": _createdBy,
      };

      debugPrint('📤 ExpenseClaim submit: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse('$_baseUrl/api/Module/Expense'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        if (!mounted) return;

        _showSuccessDialog();

      } else {
        _showError(
          'Submit failed (${response.statusCode}).\n${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Submit error: $e');

      _showError(
        'Connection failed. Please check your network.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  void _resetForm() {
    setState(() {
      _expenseDate = null;
      _expenseType = null;
      _currency = 'USD';
      _vatStatus = 'None';
      _attachedFile = null;
      _attachedFileName = null;
      _amountController.clear();
      _descriptionController.clear();
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70, height: 70,
              decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_outline, color: Color(0xFF43A047), size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'Successfully Submitted!',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Your expense claim has been submitted successfully.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop(); // ✅ use dialogContext not outer context
                  _resetForm();
                },
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              const Text('Choose Attachment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE3F2FD),
                    child: Icon(Icons.camera_alt_outlined, color: Color(0xFF1A73E8))),
                title: const Text('Take Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? img = await ImagePicker().pickImage(
                      source: ImageSource.camera, imageQuality: 80);
                  if (img != null) setState(() { _attachedFile = File(img.path); _attachedFileName = img.name; });
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(Icons.photo_library_outlined, color: Color(0xFF43A047))),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? img = await ImagePicker().pickImage(
                      source: ImageSource.gallery, imageQuality: 80);
                  if (img != null) setState(() { _attachedFile = File(img.path); _attachedFileName = img.name; });
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF3E0),
                    child: Icon(Icons.insert_drive_file_outlined, color: Color(0xFFFB8C00))),
                title: const Text('Choose File'),
                subtitle: const Text('PDF, Word, Excel, etc.'),
                onTap: () async {
                  Navigator.pop(context);
                  final result = await FilePicker.platform.pickFiles(
                    allowMultiple: false,
                    type: FileType.custom,
                    allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
                  );
                  if (result != null && result.files.single.path != null) {
                    setState(() {
                      _attachedFile = File(result.files.single.path!);
                      _attachedFileName = result.files.single.name;
                    });
                  }
                },
              ),
              if (_attachedFileName != null)
                ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFEBEE),
                      child: Icon(Icons.delete_outline, color: Colors.red)),
                  title: const Text('Remove Attachment',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() { _attachedFile = null; _attachedFileName = null; });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExpenseTypeSheet() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ExpenseTypeSheet(
        selected: _expenseType,
        primary: _primary,
        onChanged: (v) => setState(() => _expenseType = v),
      ),
    );
  }

  Future<void> _pickExpenseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
    );
    if (picked != null) setState(() => _expenseDate = picked);
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'DD-MM-YYYY';
    return '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'EXPENSE CLAIM',
          style: TextStyle(
              color: Colors.white, fontSize: 16,
              fontWeight: FontWeight.w600, letterSpacing: 0.5),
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
      child: SafeArea(
        top: false,
        bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            color: const Color(0xFFF5F7FB),
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── EMPLOYEE INFO CARD ───────────────────────────────────
                    _sectionCard(
                      title: 'Employee Info',
                      icon: Icons.person_outline,
                      color: _primary,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _primary.withAlpha(10),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _primary.withAlpha(38)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                color: _primary.withAlpha(31),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.person, color: _primary, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _empName.isEmpty ? 'Loading...' : _empName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'ID: $_empId',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Active',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF43A047),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── CLAIM DETAILS CARD ───────────────────────────────────
                    _sectionCard(
                      title: 'Claim Details',
                      icon: Icons.receipt_long_outlined,
                      color: _green,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Request Date (read-only)
                          _fieldLabel('Request Date', Icons.calendar_month_outlined),
                          const SizedBox(height: 6),
                          Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: _inputDecoration(readOnly: true),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey.shade400),
                                const SizedBox(width: 8),
                                Text(
                                  _formatDate(_requestDate),
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF1A1A2E)),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: _primary.withAlpha(20),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Today',
                                    style: TextStyle(fontSize: 11, color: _primary, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Expense Date picker
                          _fieldLabel('Expense Date', Icons.event_outlined),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: _pickExpenseDate,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 46,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: _expenseDate != null ? _green.withAlpha(10) : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _expenseDate != null ? _green.withAlpha(102) : Colors.grey.shade200,
                                  width: _expenseDate != null ? 1.5 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today_outlined, size: 16,
                                      color: _expenseDate != null ? _green : Colors.grey.shade400),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _formatDate(_expenseDate),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _expenseDate != null ? const Color(0xFF1A1A2E) : Colors.grey.shade400,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 26, height: 26,
                                    decoration: BoxDecoration(
                                        color: _expenseDate != null ? _green.withAlpha(26) : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(6)),
                                    child: Icon(Icons.keyboard_arrow_down_rounded, size: 18,
                                        color: _expenseDate != null ? _green : Colors.grey.shade400),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Expense Type
                          _fieldLabel('Expense Type', Icons.category_outlined),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: _showExpenseTypeSheet,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 46,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: _expenseType != null ? _green.withAlpha(10) : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _expenseType != null ? _green.withAlpha(102) : Colors.grey.shade200,
                                  width: _expenseType != null ? 1.5 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(_expenseTypeIcon(_expenseType), size: 16,
                                      color: _expenseType != null ? _green : Colors.grey.shade400),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _expenseType ?? 'Select expense type',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: _expenseType != null ? FontWeight.w500 : FontWeight.w400,
                                        color: _expenseType != null ? const Color(0xFF1A1A2E) : Colors.grey.shade400,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 26, height: 26,
                                    decoration: BoxDecoration(
                                        color: _expenseType != null ? _green.withAlpha(26) : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(6)),
                                    child: Icon(Icons.keyboard_arrow_down_rounded, size: 18,
                                        color: _expenseType != null ? _green : Colors.grey.shade400),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Currency + VAT toggles
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _fieldLabel('Currency', Icons.attach_money_outlined),
                                    const SizedBox(height: 6),
                                    _toggleRow(
                                      options: const ['USD', 'KHR'],
                                      selected: _currency,
                                      onTap: (v) => setState(() => _currency = v),
                                      activeColor: _green,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _fieldLabel('VAT Status', Icons.receipt_outlined),
                                    const SizedBox(height: 6),
                                    _toggleRow(
                                      options: const ['None', 'Included'],
                                      selected: _vatStatus,
                                      onTap: (v) => setState(() => _vatStatus = v),
                                      activeColor: _green,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Total Amount
                          _fieldLabel('Total Amount', Icons.payments_outlined),
                          const SizedBox(height: 6),
                          Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: _inputDecoration(),
                            child: Row(
                              children: [
                                Text(
                                  _currency == 'USD' ? '\$' : '៛',
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade500),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _amountController,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                    decoration: InputDecoration(
                                      hintText: '0.00',
                                      hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                Text(
                                  _currency,
                                  style: TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade400),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── ADDITIONAL INFO CARD ─────────────────────────────────
                    _sectionCard(
                      title: 'Additional Info',
                      icon: Icons.notes_outlined,
                      color: _purple,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // Description
                          _fieldLabel('Description', Icons.description_outlined),
                          const SizedBox(height: 6),
                          Container(
                            height: 100,
                            padding: const EdgeInsets.all(12),
                            decoration: _inputDecoration(),
                            child: TextField(
                              controller: _descriptionController,
                              maxLines: null,
                              decoration: InputDecoration(
                                hintText: 'Describe your expense...',
                                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Attachment
                          _fieldLabel('Attachment (Optional)', Icons.attach_file_outlined),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: _showAttachmentOptions,
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: _inputDecoration(),
                              child: Row(
                                children: [
                                  Icon(
                                    _attachedFileName != null
                                        ? Icons.check_circle_outline
                                        : Icons.upload_file_outlined,
                                    size: 18,
                                    color: _attachedFileName != null ? Colors.green : Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _attachedFileName ?? 'Choose file or photo...',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: _attachedFileName != null ? Colors.black87 : Colors.grey.shade400),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                        color: _primary.withAlpha(20),
                                        borderRadius: BorderRadius.circular(6)),
                                    child: Text(
                                      _attachedFileName != null ? 'Change' : 'Browse',
                                      style: TextStyle(
                                          fontSize: 12, color: _primary, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Image preview
                          if (_attachedFile != null &&
                              (_attachedFileName!.endsWith('.jpg') ||
                                  _attachedFileName!.endsWith('.jpeg') ||
                                  _attachedFileName!.endsWith('.png'))) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(_attachedFile!,
                                  height: 150, width: double.infinity, fit: BoxFit.cover),
                            ),
                          ],

                          const SizedBox(height: 20),

                          // Submit button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: _isSubmitting ? null : _submitClaim,
                              child: _isSubmitting
                                  ? const SizedBox(
                                  width: 22, height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.send_outlined, size: 18),
                                  SizedBox(width: 8),
                                  Text('Submit Claim',
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────────────────────

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14), topRight: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
      ],
    );
  }

  BoxDecoration _inputDecoration({bool readOnly = false}) {
    return BoxDecoration(
      color: readOnly ? const Color(0xFFF5F5F5) : Colors.grey.shade50,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: readOnly ? Colors.grey.shade300 : Colors.grey.shade200),
    );
  }

  Widget _toggleRow({
    required List<String> options,
    required String selected,
    required ValueChanged<String> onTap,
    required Color activeColor,
  }) {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: options.map((opt) {
          final isActive = selected == opt;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: isActive ? activeColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  boxShadow: isActive
                      ? [BoxShadow(color: activeColor.withAlpha(64), blurRadius: 4, offset: const Offset(0, 2))]
                      : [],
                ),
                child: Center(
                  child: Text(
                    opt,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : Colors.grey.shade500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _expenseTypeIcon(String? type) {
    switch (type) {
      case 'Travel / Transportation':          return Icons.flight_outlined;
      case 'Meal / Food':                      return Icons.restaurant_outlined;
      case 'Accommodation / Hotel':            return Icons.hotel_outlined;
      case 'Fuel / Petrol':                    return Icons.local_gas_station_outlined;
      case 'Parking / Toll':                   return Icons.local_parking_outlined;
      case 'Allowance / Per Diem':             return Icons.wallet_outlined;
      case 'Communication (Phone / Internet)': return Icons.phone_outlined;
      case 'Office Supplies':                  return Icons.inventory_2_outlined;
      case 'Others':                           return Icons.more_horiz_outlined;
      default:                                 return Icons.category_outlined;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Expense Type bottom sheet
// ═══════════════════════════════════════════════════════════════════════════════
class _ExpenseTypeSheet extends StatefulWidget {
  final String? selected;
  final Color primary;
  final ValueChanged<String> onChanged;

  const _ExpenseTypeSheet({
    required this.selected,
    required this.primary,
    required this.onChanged,
  });

  @override
  State<_ExpenseTypeSheet> createState() => _ExpenseTypeSheetState();
}

class _ExpenseTypeSheetState extends State<_ExpenseTypeSheet> {
  static const List<Map<String, dynamic>> _types = [
    {'label': 'Travel / Transportation', 'icon': Icons.flight_outlined,          'color': Color(0xFF1A73E8)},
    {'label': 'Meal / Food',             'icon': Icons.restaurant_outlined,       'color': Color(0xFFE53935)},
    {'label': 'Accommodation / Hotel',   'icon': Icons.hotel_outlined,            'color': Color(0xFF00897B)},
    {'label': 'Fuel / Petrol',           'icon': Icons.local_gas_station_outlined,'color': Color(0xFFF59E0B)},
    {'label': 'Parking / Toll',          'icon': Icons.local_parking_outlined,    'color': Color(0xFF8E24AA)},
    {'label': 'Allowance / Per Diem',    'icon': Icons.wallet_outlined,           'color': Color(0xFF0097A7)},
    {'label': 'Communication (Phone / Internet)', 'icon': Icons.phone_outlined,   'color': Color(0xFF43A047)},
    {'label': 'Office Supplies',         'icon': Icons.inventory_2_outlined,      'color': Color(0xFFD81B60)},
    {'label': 'Others',                  'icon': Icons.more_horiz_outlined,       'color': Color(0xFF78909C)},
  ];

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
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
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                      color: widget.primary.withAlpha(26), borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.category_outlined, color: widget.primary, size: 17),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Select Expense Type',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                    child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: Colors.grey.shade100),
          Flexible(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: _types.length,
              itemBuilder: (context, index) {
                final t = _types[index];
                final label = t['label'] as String;
                final icon = t['icon'] as IconData;
                final color = t['color'] as Color;
                final isSelected = widget.selected == label;

                return InkWell(
                  onTap: () {
                    widget.onChanged(label);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                    color: isSelected ? widget.primary.withAlpha(13) : Colors.transparent,
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: color.withAlpha((isSelected ? 0.15 : 0.08 * 255).round()),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(icon, size: 18, color: isSelected ? color : Colors.grey.shade500),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected ? widget.primary : const Color(0xFF2D2D2D),
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 22, height: 22,
                            decoration: BoxDecoration(color: widget.primary, shape: BoxShape.circle),
                            child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: safeBottom + 12),
        ],
      ),
    );
  }
}