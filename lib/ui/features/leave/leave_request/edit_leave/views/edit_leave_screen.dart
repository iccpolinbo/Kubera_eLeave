import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../../../../../../data/services/auth_service.dart';
import '../../../../../shared_widgets/alert.dart';
import '../../../../body/views/body_screen.dart';
import '../../../../home/views/home_screen.dart';


class EditLeavePage extends StatefulWidget {
  final dynamic leaveId;
  final dynamic item;

  const EditLeavePage({
    super.key,
    required this.leaveId,
    required this.item,
  });

  @override
  State<EditLeavePage> createState() => _LeaveRequestPageState();
}

class _LeaveRequestPageState extends State<EditLeavePage> {
  static const Color _primary = Color(0xFF1A73E8);
  static const Color _green = Color(0xFF00897B);
  static const Color _purple = Colors.deepPurple;
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  // User info from JWT + AuthService
  String _empId = '';
  String _empName = '';
  String _position = '';
  int _createdBy = 0;
  bool _isLoadingUser = true;

  // Number and Unit controllers
  final TextEditingController _numberController = TextEditingController();
  String _selectedUnit = 'Days';
  double _calculatedDays = 0;

  // Fixed request date (today, read-only)
  final DateTime _requestDate = DateTime.now();

  // API options
  List<Map<String, dynamic>> _leaveTypes = [];
  List<Map<String, dynamic>> _employees = [];
  bool _isLoadingOptions = true;

  // Form state
  Map<String, dynamic>? selectedLeaveType;
  String? selectedLeavePeriodType = 'Full Day';
  double? selectedLeaveDays;
  Map<String, dynamic>? selectedHandoverTo;
  DateTime? startDate;
  DateTime? endDate;
  File? _attachedFile;
  String? _attachedFileName;
  bool _isSubmitting = false;

  final TextEditingController reasonCtrl = TextEditingController();
  final TextEditingController remarksCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillFromItem();
    _loadUserInfo();
    _loadOptions();
  }

  @override
  void dispose() {
    reasonCtrl.dispose();
    remarksCtrl.dispose();
    _numberController.dispose();
    super.dispose();
  }

  // ── Prefill all fields from widget.item ──────────────────────────────────
  void _prefillFromItem() {
    final item = widget.item as Map<String, dynamic>? ?? {};

    reasonCtrl.text  = item['reason']?.toString()  ?? '';
    remarksCtrl.text = item['remarks']?.toString() ?? '';

    final period = item['leavePeriod']?.toString() ?? '';
    if (period.toLowerCase().contains('half') &&
        (period.toLowerCase().contains('am') ||
            period.toLowerCase().contains('morning'))) {
      selectedLeavePeriodType = 'Half Day AM';
      _selectedUnit = 'Half Day (Morning)';
    } else if (period.toLowerCase().contains('half') &&
        (period.toLowerCase().contains('pm') ||
            period.toLowerCase().contains('afternoon'))) {
      selectedLeavePeriodType = 'Half Day PM';
      _selectedUnit = 'Half Day (Afternoon)';
    } else {
      selectedLeavePeriodType = 'Full Day';
      _selectedUnit = 'Days';
    }

    final numMatch = RegExp(r'(\d+(\.\d+)?)').firstMatch(period);
    if (numMatch != null) {
      final numStr = numMatch.group(1)!;
      _numberController.text = numStr;
      _calculatedDays   = double.tryParse(numStr) ?? 0;
      selectedLeaveDays = _calculatedDays;
    }

    final range = item['leaveRange']?.toString() ?? '';
    final rangeParts = range.split(' to ');
    if (rangeParts.length == 2) {
      startDate = _parseDate(rangeParts[0].trim());
      endDate   = _parseDate(rangeParts[1].trim());
    }

    debugPrint('✅ Prefill done | reason=${reasonCtrl.text} | '
        'period=$period | range=$range | start=$startDate | end=$endDate');
  }

  DateTime? _parseDate(String s) {
    final p = s.split('-');
    if (p.length != 3) return null;
    return DateTime.tryParse('${p[2]}-${p[1]}-${p[0]}');
  }

  // ── Match options with full debug logging ─────────────────────────────────
  void _matchOptionsToItem() {
    final item = widget.item as Map<String, dynamic>? ?? {};

    final leaveTypeName = item['leaveType']?.toString() ?? '';
    debugPrint('🔍 Trying to match leaveType: "$leaveTypeName"');
    debugPrint('🔍 Available types: ${_leaveTypes.map(_leaveTypeLabel).toList()}');

    if (leaveTypeName.isNotEmpty) {
      final match = _leaveTypes.where((t) =>
      _leaveTypeLabel(t).toLowerCase() == leaveTypeName.toLowerCase()
      ).firstOrNull;
      if (match != null && mounted) {
        setState(() => selectedLeaveType = match);
        debugPrint('✅ Matched leaveType: $leaveTypeName');
        debugPrint('✅ Matched object keys: ${match.keys.toList()}');
        debugPrint('✅ Full matched object: $match');
      } else {
        debugPrint('❌ No match found for leaveType: "$leaveTypeName"');
      }
    }

    final handoverName = item['handoverTo']?.toString() ?? '';
    if (handoverName.isNotEmpty) {
      final match = _employees.where((e) =>
      _employeeLabel(e).toLowerCase() == handoverName.toLowerCase()
      ).firstOrNull;
      if (match != null && mounted) {
        setState(() => selectedHandoverTo = match);
        debugPrint('✅ Matched handover: $handoverName');
      } else {
        debugPrint('❌ No match found for handover: "$handoverName"');
      }
    }
  }

  // ── Day calculation ───────────────────────────────────────────────────────
  void _calculateTotalDays() {
    final number = double.tryParse(_numberController.text) ?? 0;
    double days;
    switch (_selectedUnit) {
      case 'Weeks':  days = number * 7;  break;
      case 'Months': days = number * 30; break;
      default:       days = number;
    }
    if (selectedLeavePeriodType == 'Half Day AM' ||
        selectedLeavePeriodType == 'Half Day PM') {
      if (days == 1) days = 0.5;
    }
    setState(() {
      _calculatedDays   = days;
      selectedLeaveDays = days;
    });
    if (startDate != null && _calculatedDays > 0) {
      _autoCalculateEndDate();
    } else if (_calculatedDays == 0) {
      setState(() => endDate = null);
    }
  }

  void _autoCalculateEndDate() {
    if (startDate != null && _calculatedDays > 0) {
      int daysToAdd = _calculatedDays.toInt();
      if (selectedLeavePeriodType == 'Half Day AM' ||
          selectedLeavePeriodType == 'Half Day PM') {
        daysToAdd = 0;
      } else if (daysToAdd > 0) {
        daysToAdd = daysToAdd - 1;
      }
      setState(() => endDate = startDate!.add(Duration(days: daysToAdd)));
    }
  }

  void _stepNumber(int delta) {
    final current = int.tryParse(_numberController.text) ?? 0;
    final next = (current + delta).clamp(0, 999);
    _numberController.text = next.toString();
    _numberController.selection =
        TextSelection.collapsed(offset: _numberController.text.length);
    _calculateTotalDays();
  }

  // ── Load user info ────────────────────────────────────────────────────────
  Future<void> _loadUserInfo() async {
    try {
      final data  = await AuthService.getUserInfo();
      final token = await AuthService.getToken();
      String empId     = '';
      int    createdBy = 0;
      if (token != null && token.isNotEmpty) {
        try {
          final parts    = token.split('.');
          String payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
          switch (payload.length % 4) {
            case 2: payload += '=='; break;
            case 3: payload += '=';  break;
          }
          final decoded = jsonDecode(
              utf8.decode(base64Decode(payload))) as Map<String, dynamic>;
          empId = decoded[
          'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier']
              ?.toString() ?? '';
          createdBy = int.tryParse(empId) ?? 0;
        } catch (e) {
          debugPrint('JWT decode error: $e');
          empId     = await AuthService.getUserCode();
          createdBy = int.tryParse(empId) ?? 0;
        }
      }
      if (mounted) {
        setState(() {
          _empId     = empId;
          _createdBy = createdBy;
          _empName   = data['UserName'] ?? '';
          _position  = data['Position'] ?? '';
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      debugPrint('❌ _loadUserInfo error: $e');
      if (mounted) setState(() => _isLoadingUser = false);
    }
  }

  // ── Load leave types + employees ──────────────────────────────────────────
  Future<void> _loadOptions() async {
    setState(() => _isLoadingOptions = true);
    final token = await AuthService.getToken();
    final headers = {
      'Authorization': 'Bearer ${token ?? ''}',
      'Accept': 'application/json',
    };
    await Future.wait([_fetchLeaveTypes(headers), _fetchEmployees(headers)]);
    _matchOptionsToItem();
    if (mounted) setState(() => _isLoadingOptions = false);
  }

  Future<void> _fetchLeaveTypes(Map<String, String> headers) async {
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/api/Master/AttributeRule/GetAll'),
        headers: headers,
      ).timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) {
        final dynamic decoded = jsonDecode(res.body);
        List<dynamic> all = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['result'] ?? decoded['items'] ?? []);
        final types = all.where((item) {
          final m      = item as Map<String, dynamic>;
          final type   = (m['type']   ?? m['Type']   ?? '').toString();
          final active = (m['active'] ?? m['Active'] ?? 'Y').toString();
          return type == 'AbsenceType' && active == 'Y';
        }).map((e) => e as Map<String, dynamic>).toList();
        if (mounted) setState(() => _leaveTypes = types);
      }
    } catch (e) {
      debugPrint('LeaveType error: $e');
    }
  }

  Future<void> _fetchEmployees(Map<String, String> headers) async {
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/api/Master/User/GetAllEmployees?username=eadmin'),
        headers: headers,
      ).timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) {
        final dynamic d = jsonDecode(res.body);
        List<dynamic> list = d is List
            ? d
            : (d['data'] ?? d['result'] ?? d['employees'] ?? []);
        if (mounted) setState(() =>
        _employees = list.cast<Map<String, dynamic>>());
      }
    } catch (e) {
      debugPrint('Employees error: $e');
    }
  }

  // ── Submit leave ──────────────────────────────────────────────────────────
  // Replace your _submitLeave method with this:

  Future<void> _submitLeave() async {
    // Validation
    if (selectedLeaveType == null) {
      _showErr('Please select a Leave Type.');
      return;
    }
    if (selectedLeavePeriodType == null) {
      _showErr('Please select a Leave Period Type.');
      return;
    }
    if (_numberController.text.trim().isEmpty) {
      _showErr('Please enter number of days/weeks/months.');
      return;
    }
    if (startDate == null) {
      _showErr('Please select a Start Date.');
      return;
    }
    if (endDate == null) {
      _showErr('Please select an End Date.');
      return;
    }
    if (endDate!.isBefore(startDate!)) {
      _showErr('End Date cannot be before Start Date.');
      return;
    }
    if (reasonCtrl.text.trim().isEmpty) {
      _showErr('Please enter a Reason.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final token = await AuthService.getToken();

      // ── Extract numeric leave record ID from e.g. 'LV-2026-003' ──────────
      String idValue = widget.leaveId.toString();
      int numericId = 0;
      final RegExp numRegex = RegExp(r'(\d+)');
      final matches = numRegex.allMatches(idValue);
      if (matches.isNotEmpty) {
        numericId = int.tryParse(matches.last.group(0) ?? '0') ?? 0;
      } else {
        numericId = int.tryParse(idValue) ?? 0;
      }
      debugPrint('📌 Original ID: $idValue -> Numeric ID: $numericId');

      // ── Extract timeOffType: ONLY numeric values are valid ───────────────
      debugPrint('📋 leaveType keys  : ${selectedLeaveType!.keys.toList()}');
      debugPrint('📋 leaveType object: $selectedLeaveType');

      final List<String> priorityFields = [
        'id', 'ID', 'Id',
        'ruleId', 'RuleId', 'ruleID', 'RuleID',
        'leaveTypeId', 'LeaveTypeId', 'leaveTypeID',
        'attributeId', 'AttributeId', 'attributeID',
        'absenceId', 'AbsenceId', 'absenceID',
        'typeId', 'TypeId', 'typeID',
        'code', 'Code',
        'attributeCode', 'AttributeCode',
        'absenceCode', 'AbsenceCode',
        'seq', 'Seq', 'sequence', 'Sequence',
        'no', 'No', 'number', 'Number',
        'value', 'Value',
      ];

      String timeOffType = '';

      // Priority pass
      for (final field in priorityFields) {
        final raw = selectedLeaveType![field];
        if (raw == null) continue;
        final val = raw.toString().trim();
        if (val.isNotEmpty && int.tryParse(val) != null) {
          timeOffType = val;
          debugPrint('✅ timeOffType via priority field "$field": $timeOffType');
          break;
        }
      }

      // Exhaustive pass
      if (timeOffType.isEmpty) {
        for (final entry in selectedLeaveType!.entries) {
          final val = entry.value?.toString().trim() ?? '';
          if (val.isNotEmpty && int.tryParse(val) != null) {
            timeOffType = val;
            debugPrint('✅ timeOffType via exhaustive scan "${entry.key}": $timeOffType');
            break;
          }
        }
      }

      if (timeOffType.isEmpty) {
        debugPrint('❌ No numeric field found in leaveType object.');
        if (mounted) {
          setState(() => _isSubmitting = false);
          _showErr('Invalid leave type selected. Please contact support.');
        }
        return;
      }

      debugPrint('📌 Leave Type label    : ${_leaveTypeLabel(selectedLeaveType!)}');
      debugPrint('📌 timeOffType (final) : $timeOffType');

      // FIX: Use the correct API endpoint with ID in the URL
      final String updateUrl = '$_baseUrl/api/Leave/Update$numericId';
      debugPrint('📤 UPDATE URL: $updateUrl');

      final int handoverID = selectedHandoverTo != null
          ? int.tryParse(_pick(selectedHandoverTo,
          ['empID', 'EmpID', 'id', 'ID', 'employeeId'])) ?? 0
          : 0;

      String attachmentStr = '';
      if (_attachedFile != null) {
        final bytes = await _attachedFile!.readAsBytes();
        attachmentStr = base64Encode(bytes);
      }

      // Build leave dates list
      final List<Map<String, String>> leaveDates = [];
      DateTime cursor = startDate!;
      while (!cursor.isAfter(endDate!)) {
        leaveDates.add({'leaveDate': cursor.toIso8601String()});
        cursor = cursor.add(const Duration(days: 1));
      }

      // Simplified payload - DO NOT include 'id' in body since it's in URL
      final payload = {
        'empID': int.tryParse(_empId) ?? _createdBy,
        'empName': _empName,
        'timeOffType': timeOffType,
        'startDate': startDate!.toIso8601String(),
        'endDate': endDate!.toIso8601String(),
        'reasonCode': reasonCtrl.text.trim(),
        'remarks': remarksCtrl.text.trim(),
        'handoverTo': handoverID,
        'attachment': attachmentStr,
        'attachmentInfo': _attachedFileName ?? '',
        'leaveDates': leaveDates,
        'UpdateBy': _empName,
        'Comments': reasonCtrl.text.trim(),
        'AppStatus': 'Pending',
      };

      debugPrint('📤 Payload: ${jsonEncode(payload)}');

      final res = await http.post(
        Uri.parse(updateUrl),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 30));

      debugPrint('📥 Response status: ${res.statusCode}');
      debugPrint('📥 Response body: ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201 || res.statusCode == 204) {
        if (!mounted) return;
        _showSuccessDialog();
      } else {
        String errMsg = 'Update failed.';
        try {
          final eb = jsonDecode(res.body);
          errMsg = eb['message'] ?? eb['Message'] ?? eb['error'] ?? 'Validation Failed';
          if (eb['errors'] != null) {
            if (eb['errors'] is List) {
              final errors = eb['errors'] as List;
              errMsg = errors.map((e) => e['message'] ?? e.toString()).join('\n');
            } else if (eb['errors'] is Map) {
              final errors = eb['errors'] as Map;
              errMsg = errors.values.join('\n');
            }
          }
        } catch (_) {
          if (res.body.isNotEmpty) errMsg = res.body;
        }
        _showErr(errMsg);
      }
    } catch (e) {
      debugPrint('❌ Update error: $e');
      _showErr('Connection failed. Please check your network.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Attachment picker ─────────────────────────────────────────────────────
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
              const Text('Add Attachment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ListTile(
                leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE3F2FD),
                    child: Icon(Icons.camera_alt_outlined, color: Color(0xFF1A73E8))),
                title: const Text('Take Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? img = await ImagePicker()
                      .pickImage(source: ImageSource.camera, imageQuality: 80);
                  if (img != null) {
                    setState(() {
                      _attachedFile     = File(img.path);
                      _attachedFileName = img.name;
                    });
                  }
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(Icons.photo_library_outlined, color: Color(0xFF43A047))),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? img = await ImagePicker()
                      .pickImage(source: ImageSource.gallery, imageQuality: 80);
                  if (img != null) {
                    setState(() {
                      _attachedFile     = File(img.path);
                      _attachedFileName = img.name;
                    });
                  }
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
                      _attachedFile     = File(result.files.single.path!);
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
                    setState(() {
                      _attachedFile     = null;
                      _attachedFileName = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Success dialog — returns updated item map to LeaveReviewPage ──────────
  void _showSuccessDialog() {
    final pageContext = context;

    // Build updated item to pass back to LeaveReviewPage
    final updatedItem = Map<String, dynamic>.from(
        widget.item as Map<String, dynamic>? ?? {});
    updatedItem['reason']      = reasonCtrl.text.trim();
    updatedItem['remarks']     = remarksCtrl.text.trim();
    updatedItem['leaveType']   = selectedLeaveType != null
        ? _leaveTypeLabel(selectedLeaveType!)
        : updatedItem['leaveType'];
    updatedItem['handoverTo']  = selectedHandoverTo != null
        ? _employeeLabel(selectedHandoverTo!)
        : updatedItem['handoverTo'];
    updatedItem['leavePeriod'] = _getPeriodDisplayText();
    updatedItem['leaveRange']  = startDate != null && endDate != null
        ? '${_formatDate(startDate!)} to ${_formatDate(endDate!)}'
        : updatedItem['leaveRange'];
    updatedItem['status']      = 'Pending';

    showDialog(
      context: pageContext,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70, height: 70,
              decoration: const BoxDecoration(
                  color: Color(0xFFE8F5E9), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_outline,
                  color: Color(0xFF43A047), size: 40),
            ),
            const SizedBox(height: 16),
            const Text('Successfully Updated!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text('Your leave request has been updated.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Navigator.of(dialogContext).pop();             // close dialog
                  if (mounted) {
                    Navigator.of(pageContext).pop(updatedItem);  // return data
                  }
                },
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  void _showErr(String msg) {
    if (!mounted) return;
    AppAlert.show(context, type: AlertType.error, message: msg);
  }

  String _pick(Map<String, dynamic>? map, List<String> keys,
      [String fallback = '']) {
    if (map == null) return fallback;
    for (final k in keys) {
      if (map[k] != null && map[k].toString().isNotEmpty) {
        return map[k].toString();
      }
    }
    return fallback;
  }

  String _leaveTypeLabel(Map<String, dynamic> t) =>
      (t['description'] ?? t['Description'] ?? t['name'] ?? t['Name'] ?? '')
          .toString();

  String _employeeLabel(Map<String, dynamic> e) =>
      _pick(e, ['empName', 'fullName', 'name', 'Name', 'employeeName', 'userName']);

  String _getPeriodDisplayText() {
    if (selectedLeavePeriodType == null) return 'Not selected';
    if (_calculatedDays > 0) {
      final number = double.tryParse(_numberController.text) ?? 0;
      return '$number $_selectedUnit ($selectedLeavePeriodType)';
    }
    return '$_selectedUnit ($selectedLeavePeriodType)';
  }

  String _calcDays() {
    if (_calculatedDays > 0) {
      return '$_calculatedDays ${_calculatedDays == 1 ? 'day' : 'days'}';
    }
    return '-';
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? (startDate ?? DateTime.now())
          : (endDate ?? startDate ?? DateTime.now()),
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
          if (_calculatedDays > 0) _autoCalculateEndDate();
        } else {
          if (_calculatedDays > 0) {
            _showErr('End date is automatically calculated. Adjust the number of days instead.');
          } else {
            endDate = picked;
          }
        }
      });
    }
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'DD-MM-YYYY';
    return '${d.day.toString().padLeft(2, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-${d.year}';
  }

  // ── Unit sheet ────────────────────────────────────────────────────────────
  void _showUnitSheet() {
    const units = [
      'Half Day (Morning)',
      'Half Day (Afternoon)',
      'Days',
      'Weeks',
      'Months',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(children: [
                Icon(Icons.calendar_today_outlined,
                    color: Color(0xFF00897B), size: 20),
                SizedBox(width: 10),
                Text('Select Unit',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ]),
            ),
            const Divider(height: 1),
            ...units.map((unit) {
              final isSelected = _selectedUnit == unit;
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedUnit = unit;
                    if (unit == 'Half Day (Morning)') {
                      selectedLeavePeriodType = 'Half Day AM';
                    } else if (unit == 'Half Day (Afternoon)') {
                      selectedLeavePeriodType = 'Half Day PM';
                    } else {
                      selectedLeavePeriodType = 'Full Day';
                    }
                  });
                  _calculateTotalDays();
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  color: isSelected ? _green.withAlpha(13) : Colors.transparent,
                  child: Row(children: [
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _green.withAlpha(26)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        unit == 'Days'
                            ? Icons.calendar_today_outlined
                            : unit == 'Weeks'
                            ? Icons.date_range_outlined
                            : Icons.calendar_month_outlined,
                        size: 16,
                        color: isSelected ? _green : Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(unit,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected ? _green : const Color(0xFF2D2D2D),
                          )),
                    ),
                    if (isSelected)
                      Container(
                        width: 22, height: 22,
                        decoration: const BoxDecoration(
                            color: Color(0xFF00897B), shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded,
                            size: 13, color: Colors.white),
                      ),
                  ]),
                ),
              );
            }),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  // ── Split Period Selector ─────────────────────────────────────────────────
  Widget _buildSplitPeriodSelector() {
    final hasValue = _numberController.text.isNotEmpty &&
        (double.tryParse(_numberController.text) ?? 0) > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: hasValue ? _green.withAlpha(128) : Colors.grey.shade300,
              width: hasValue ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withAlpha(13),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Row(children: [
            Expanded(
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: hasValue ? const Color(0xFF1A1A2E) : Colors.grey.shade400,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: '0',
                      hintStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade300),
                      contentPadding: const EdgeInsets.only(left: 8),
                      isDense: true,
                    ),
                    onChanged: (_) => _calculateTotalDays(),
                  ),
                ),
                Container(
                  width: 32,
                  decoration: BoxDecoration(
                      border: Border(left: BorderSide(color: Colors.grey.shade200))),
                  child: Column(children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _stepNumber(1),
                        child: Container(
                          color: Colors.grey.shade50,
                          child: Center(
                            child: Icon(Icons.keyboard_arrow_up_rounded,
                                size: 18, color: Colors.grey.shade600),
                          ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: Colors.grey.shade200),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _stepNumber(-1),
                        child: Container(
                          color: Colors.grey.shade50,
                          child: Center(
                            child: Icon(Icons.keyboard_arrow_down_rounded,
                                size: 18, color: Colors.grey.shade600),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
            Container(width: 1, color: Colors.grey.shade200),
            GestureDetector(
              onTap: _showUnitSheet,
              child: Container(
                width: 200,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_selectedUnit,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A2E))),
                    Icon(Icons.keyboard_arrow_down_rounded,
                        size: 20, color: _green.withAlpha(178)),
                  ],
                ),
              ),
            ),
          ]),
        ),
        if (_calculatedDays > 0)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _green.withAlpha(26),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.info_outline, size: 12, color: _green),
                const SizedBox(width: 6),
                Text(
                  'Total: $_calculatedDays ${_calculatedDays == 1 ? "day" : "days"}',
                  style: TextStyle(
                      fontSize: 11, color: _green, fontWeight: FontWeight.w600),
                ),
              ]),
            ),
          ),
      ],
    );
  }

  // ── Leave Type selector ───────────────────────────────────────────────────
  Widget _buildLeaveTypeSelector() {
    final isActive = selectedLeaveType != null;
    return GestureDetector(
      onTap: _leaveTypes.isEmpty ? null : _showLeaveTypeSheet,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? _primary.withAlpha(10) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? _primary.withAlpha(102) : Colors.grey.shade200,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Icon(Icons.category_outlined,
              size: 16, color: isActive ? _primary : Colors.grey.shade400),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isActive ? _leaveTypeLabel(selectedLeaveType!) : 'Select leave type',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                color: isActive ? const Color(0xFF1A1A2E) : Colors.grey.shade400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
              color: isActive ? _primary.withAlpha(26) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: isActive ? _primary : Colors.grey.shade400),
          ),
        ]),
      ),
    );
  }

  void _showLeaveTypeSheet() {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _LeaveTypeSheet(
        types: _leaveTypes,
        selected: selectedLeaveType,
        primary: _primary,
        labelExtractor: _leaveTypeLabel,
        onChanged: (v) => setState(() => selectedLeaveType = v),
      ),
    );
  }

  // ── Handover dropdown ─────────────────────────────────────────────────────
  Widget _buildHandoverDropdown() {
    final isActive = selectedHandoverTo != null;
    return GestureDetector(
      onTap: _employees.isEmpty ? null : _showHandoverSheet,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? _primary.withAlpha(10) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? _primary.withAlpha(102) : Colors.grey.shade200,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          Icon(
            isActive ? Icons.person_rounded : Icons.person_search_outlined,
            size: 16,
            color: isActive ? _primary : Colors.grey.shade400,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isActive ? _employeeLabel(selectedHandoverTo!) : 'Select person',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                color: isActive ? const Color(0xFF1A1A2E) : Colors.grey.shade400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isActive)
            GestureDetector(
              onTap: () => setState(() => selectedHandoverTo = null),
              child: Container(
                width: 22, height: 22,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                    color: Colors.grey.shade200, shape: BoxShape.circle),
                child: Icon(Icons.close_rounded,
                    size: 13, color: Colors.grey.shade600),
              ),
            ),
          Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
              color: isActive ? _primary.withAlpha(26) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: isActive ? _primary : Colors.grey.shade400),
          ),
        ]),
      ),
    );
  }

  void _showHandoverSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _HandoverPickerSheet(
        employees: _employees,
        selected: selectedHandoverTo,
        primary: _primary,
        labelExtractor: _employeeLabel,
        onChanged: (v) => setState(() => selectedHandoverTo = v),
      ),
    );
  }

  // ── Date box ──────────────────────────────────────────────────────────────
  Widget _dateBox(DateTime? date, Color activeColor, {bool isEndDate = false}) {
    final autoLocked = isEndDate && _calculatedDays > 0 && startDate != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: autoLocked
            ? Colors.grey.shade100
            : (date != null ? activeColor.withAlpha(10) : Colors.grey.shade50),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: autoLocked
              ? Colors.grey.shade300
              : (date != null ? activeColor.withAlpha(102) : Colors.grey.shade200),
          width: (date != null && !autoLocked) ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatDate(date),
            style: TextStyle(
              fontSize: 13,
              color: autoLocked
                  ? Colors.grey.shade600
                  : (date != null ? const Color(0xFF1A1A2E) : Colors.grey.shade400),
            ),
          ),
          if (!autoLocked)
            Container(
              width: 26, height: 26,
              decoration: BoxDecoration(
                color: date != null ? activeColor.withAlpha(26) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: date != null ? activeColor : Colors.grey.shade400),
            ),
          if (autoLocked)
            Container(
              width: 26, height: 26,
              decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(6)),
              child: Icon(Icons.lock_outline, size: 16, color: Colors.grey.shade500),
            ),
        ],
      ),
    );
  }

  Widget _loadingField() => Container(
    height: 46,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: _inputDecoration(),
    child: Row(children: [
      const SizedBox(
          width: 16, height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: _primary)),
      const SizedBox(width: 10),
      Text('Loading...', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
    ]),
  );

  Widget _textArea({
    required TextEditingController controller,
    required String hint,
    int maxLines = 3,
  }) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            isDense: true,
          ),
        ),
      );

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 8,
                offset: const Offset(0, 3))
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
              child: Row(children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(title,
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700, color: color)),
              ]),
            ),
            Padding(padding: const EdgeInsets.all(16), child: child),
          ],
        ),
      );

  Widget _fieldLabel(String label, IconData icon) => Row(children: [
    Icon(icon, size: 14, color: Colors.grey.shade500),
    const SizedBox(width: 6),
    Text(label,
        style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
  ]);

  Widget _summaryRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        Text(value.isNotEmpty ? value : '-',
            style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
      ],
    ),
  );

  BoxDecoration _inputDecoration({bool readOnly = false}) => BoxDecoration(
    color: readOnly ? const Color(0xFFF5F5F5) : Colors.grey.shade50,
    borderRadius: BorderRadius.circular(10),
    border: Border.all(
        color: readOnly ? Colors.grey.shade300 : Colors.grey.shade200),
  );

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isEndDateAutoCalculated = _calculatedDays > 0 && startDate != null;

    return BodyPage(
      title: const Center(
        child: Text(
          'EDIT LEAVES',
          style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ],
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Employee Info ─────────────────────────────────────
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
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                          color: _primary.withAlpha(31), shape: BoxShape.circle),
                      child: const Icon(Icons.person, color: _primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _isLoadingUser
                          ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 14, width: 130,
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(4))),
                          const SizedBox(height: 6),
                          Container(height: 12, width: 90,
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(4))),
                        ],
                      )
                          : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _empName.isNotEmpty ? _empName : 'User Name',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A2E)),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _position.isNotEmpty ? _position : 'Position',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(20)),
                      child: const Text('Active',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF43A047),
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 14),

              // ── Employee Details ──────────────────────────────────
              _sectionCard(
                title: 'Employee Details',
                icon: Icons.badge_outlined,
                color: _primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Request Date', Icons.calendar_month_outlined),
                    const SizedBox(height: 6),
                    Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: _inputDecoration(readOnly: true),
                      child: Row(children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 16, color: Colors.grey.shade400),
                        const SizedBox(width: 8),
                        Text(_formatDate(_requestDate),
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF1A1A2E))),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              color: _primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(6)),
                          child: Text('Today',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: _primary,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    _fieldLabel('Handover To', Icons.person_search_outlined),
                    const SizedBox(height: 6),
                    _isLoadingOptions ? _loadingField() : _buildHandoverDropdown(),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Leave Details ─────────────────────────────────────
              _sectionCard(
                title: 'Leave Details',
                icon: Icons.event_note_outlined,
                color: _green,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Leave Type', Icons.category_outlined),
                    const SizedBox(height: 6),
                    _isLoadingOptions ? _loadingField() : _buildLeaveTypeSelector(),
                    const SizedBox(height: 14),
                    _fieldLabel('Leave Period', Icons.timelapse_outlined),
                    const SizedBox(height: 6),
                    _buildSplitPeriodSelector(),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Start Date', Icons.today_outlined),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () => _pickDate(true),
                              child: _dateBox(startDate, _green),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('End Date', Icons.event_outlined),
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () => _pickDate(false),
                              child: _dateBox(endDate, _green, isEndDate: true),
                            ),
                          ],
                        ),
                      ),
                    ]),
                    if (isEndDateAutoCalculated && endDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: _green.withAlpha(26),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(children: [
                            Icon(Icons.calculate, size: 16, color: _green),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'End date auto-calculated: ${_formatDate(endDate)} '
                                    '(${_calculatedDays.toInt()} day(s))',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: _green,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                          ]),
                        ),
                      ),
                    const SizedBox(height: 14),
                    _fieldLabel('Reason', Icons.notes_outlined),
                    const SizedBox(height: 6),
                    _textArea(controller: reasonCtrl, hint: 'Enter reason...'),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Remarks & Attachment ──────────────────────────────
              _sectionCard(
                title: 'Remarks & Attachment',
                icon: Icons.notes_outlined,
                color: _purple,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Remarks', Icons.edit_note_outlined),
                    const SizedBox(height: 6),
                    _textArea(
                        controller: remarksCtrl,
                        hint: 'Write your remarks here...',
                        maxLines: 4),
                    const SizedBox(height: 14),
                    _fieldLabel('Attachment (Optional)', Icons.attach_file_outlined),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: _showAttachmentOptions,
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: _inputDecoration(),
                        child: Row(children: [
                          Icon(
                            _attachedFileName != null
                                ? Icons.check_circle_outline
                                : Icons.upload_file_outlined,
                            size: 18,
                            color: _attachedFileName != null
                                ? Colors.green
                                : Colors.grey.shade500,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _attachedFileName ?? 'Choose file or take photo...',
                              style: TextStyle(
                                fontSize: 13,
                                color: _attachedFileName != null
                                    ? Colors.black87
                                    : Colors.grey.shade400,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                                color: _primary.withAlpha(20),
                                borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              _attachedFileName != null ? 'Change' : 'Browse',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: _primary,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ]),
                      ),
                    ),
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
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ── Leave Summary ─────────────────────────────────────
              _sectionCard(
                title: 'Leave Summary',
                icon: Icons.receipt_long_outlined,
                color: Colors.orange,
                child: Column(children: [
                  _summaryRow('Employee', _empName.isNotEmpty ? _empName : '-'),
                  _summaryRow('Leave Type',
                      selectedLeaveType != null ? _leaveTypeLabel(selectedLeaveType!) : '-'),
                  _summaryRow('Leave Period', _getPeriodDisplayText()),
                  _summaryRow('Start Date', _formatDate(startDate)),
                  _summaryRow('End Date', _formatDate(endDate)),
                  _summaryRow('Total Days', _calcDays()),
                  _summaryRow('Handover To',
                      selectedHandoverTo != null ? _employeeLabel(selectedHandoverTo!) : '-'),
                ]),
              ),
              const SizedBox(height: 20),

              // ── Buttons ───────────────────────────────────────────
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: Colors.red.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel',
                        style: TextStyle(
                            color: Colors.red.shade400,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isSubmitting ? null : _submitLeave,
                    child: _isSubmitting
                        ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                        : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.save_outlined, size: 16),
                        SizedBox(width: 6),
                        Text('Update Request',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Handover Picker Sheet ─────────────────────────────────────────────────────
class _HandoverPickerSheet extends StatefulWidget {
  final List<Map<String, dynamic>> employees;
  final Map<String, dynamic>? selected;
  final Color primary;
  final String Function(Map<String, dynamic>) labelExtractor;
  final ValueChanged<Map<String, dynamic>?> onChanged;

  const _HandoverPickerSheet({
    required this.employees,
    required this.selected,
    required this.primary,
    required this.labelExtractor,
    required this.onChanged,
  });

  @override
  State<_HandoverPickerSheet> createState() => _HandoverPickerSheetState();
}

class _HandoverPickerSheetState extends State<_HandoverPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<Map<String, dynamic>> get _filtered {
    if (_query.isEmpty) return widget.employees;
    final q = _query.toLowerCase();
    return widget.employees
        .where((e) => widget.labelExtractor(e).toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered      = _filtered;
    final selectedLabel = widget.selected != null
        ? widget.labelExtractor(widget.selected!)
        : null;

    return Container(
      constraints:
      BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 40, height: 4,
          margin: const EdgeInsets.only(top: 12, bottom: 16),
          decoration: BoxDecoration(
              color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.person_search_outlined,
                  size: 18, color: widget.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Select Handover Person',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E2A3B))),
                const SizedBox(height: 2),
                Text('${widget.employees.length} employees available',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ]),
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Icon(Icons.close_rounded,
                    size: 16, color: Colors.grey.shade600),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: _searchCtrl,
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(fontSize: 13, color: Color(0xFF1E2A3B)),
              decoration: InputDecoration(
                hintText: 'Search by name...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                prefixIcon: Icon(Icons.search_rounded,
                    size: 18, color: Colors.grey.shade400),
                suffixIcon: _query.isNotEmpty
                    ? GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                  child: Icon(Icons.close_rounded,
                      size: 16, color: Colors.grey.shade400),
                )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(children: [
            Text('${filtered.length} result${filtered.length == 1 ? '' : 's'}',
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500)),
            if (widget.selected != null) ...[
              const Spacer(),
              GestureDetector(
                onTap: () {
                  widget.onChanged(null);
                  Navigator.pop(context);
                },
                child: Text('Clear selection',
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.primary,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      decorationColor: widget.primary,
                    )),
              ),
            ],
          ]),
        ),
        Divider(height: 1, color: Colors.grey.shade100),
        Flexible(
          child: filtered.isEmpty
              ? Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.search_off_rounded, size: 40, color: Colors.grey.shade300),
              const SizedBox(height: 8),
              Text('No employees found',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
            ]),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final emp      = filtered[i];
              final label    = widget.labelExtractor(emp);
              final isSelected = selectedLabel == label;
              final initial  = label.isNotEmpty ? label[0].toUpperCase() : '?';
              return InkWell(
                onTap: () {
                  widget.onChanged(emp);
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 3),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? widget.primary.withAlpha(15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? Border.all(color: widget.primary.withAlpha(64))
                        : null,
                  ),
                  child: Row(children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? widget.primary.withAlpha(38)
                            : Colors.grey.shade100,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? widget.primary.withAlpha(76)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Center(
                        child: Text(initial,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? widget.primary
                                  : Colors.grey.shade500,
                            )),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? widget.primary
                                : const Color(0xFF2D2D2D),
                          ),
                          overflow: TextOverflow.ellipsis),
                    ),
                    if (isSelected)
                      Container(
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                            color: widget.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded,
                            size: 13, color: Colors.white),
                      ),
                  ]),
                ),
              );
            },
          ),
        ),
        SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
      ]),
    );
  }
}

// ── Leave Type Sheet ──────────────────────────────────────────────────────────
class _LeaveTypeSheet extends StatelessWidget {
  final List<Map<String, dynamic>> types;
  final Map<String, dynamic>? selected;
  final Color primary;
  final String Function(Map<String, dynamic>) labelExtractor;
  final ValueChanged<Map<String, dynamic>> onChanged;

  const _LeaveTypeSheet({
    required this.types,
    required this.selected,
    required this.primary,
    required this.labelExtractor,
    required this.onChanged,
  });

  static const List<Color> _palette = [
    Color(0xFF1A73E8), Color(0xFF00897B), Color(0xFFE53935),
    Color(0xFFF59E0B), Color(0xFF8E24AA), Color(0xFF0097A7),
    Color(0xFF43A047), Color(0xFFD81B60), Color(0xFF78909C),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints:
      BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                  color: primary.withAlpha(26),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.category_outlined, color: primary, size: 17),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Select Leave Type',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E))),
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 30, height: 30,
                decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.close_rounded,
                    size: 16, color: Colors.grey.shade600),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        Divider(height: 1, color: Colors.grey.shade100),
        Flexible(
          child: types.isEmpty
              ? Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.inbox_outlined, size: 40, color: Colors.grey.shade300),
              const SizedBox(height: 8),
              Text('No leave types available',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
            ]),
          )
              : ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: types.length,
            itemBuilder: (context, i) {
              final t        = types[i];
              final label    = labelExtractor(t);
              final color    = _palette[i % _palette.length];
              final isSelected = selected != null &&
                  labelExtractor(selected!) == label;
              return InkWell(
                onTap: () {
                  onChanged(t);
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 13),
                  color: isSelected
                      ? primary.withAlpha(13)
                      : Colors.transparent,
                  child: Row(children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: color.withAlpha(
                            (isSelected ? 0.15 : 0.08 * 255).round()),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(Icons.event_note_outlined,
                          size: 18,
                          color: isSelected ? color : Colors.grey.shade500),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isSelected
                                ? primary
                                : const Color(0xFF2D2D2D),
                          )),
                    ),
                    if (isSelected)
                      Container(
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                            color: primary, shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded,
                            size: 13, color: Colors.white),
                      ),
                  ]),
                ),
              );
            },
          ),
        ),
        SizedBox(height: MediaQuery.of(context).padding.bottom + 12),
      ]),
    );
  }
}