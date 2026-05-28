import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../../../../../../data/services/auth_service.dart';
import '../../../../home/views/home_screen.dart';
import '../../views/onside_report_screen.dart';

class EditOnsideRequestPage extends StatefulWidget {
  final OnsideSupportRecord record;
  final VoidCallback? onUpdated;

  const EditOnsideRequestPage({
    super.key,
    required this.record,
    this.onUpdated,
  });

  @override
  State<EditOnsideRequestPage> createState() => _EditOnsideRequestPageState();
}

class _EditOnsideRequestPageState extends State<EditOnsideRequestPage> {
  static const Color _primary = Color(0xFF1A73E8);
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  bool isMultiple = true;

  final DateTime requestDate = DateTime.now();

  DateTime? rangeStart;
  DateTime? rangeEnd;
  String? selectedCompany;
  String? selectedSupportType;
  List<DateTime> multipleDates = [];
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _showCalendar = false;
  bool _isSubmitting = false;
  bool _isLoadingCompanies = false;

  String? _attachedFileName;
  File? _attachedFile;
  String? _existingAttachment;
  bool _isAttachmentChanged = false;

  String _empId = '';
  String _empName = '';
  String _empPosition = '';
  bool _isLoadingUser = true;

  List<Map<String, dynamic>> _companies = [];

  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 30);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);

  final TextEditingController _purposeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadCompanies();
    _populateFormWithRecord();
  }

  void _populateFormWithRecord() {
    if (widget.record.requestDate.isNotEmpty) {
      try {
        final dateStr = widget.record.requestDate;
        if (dateStr.contains('-')) {
          final parts = dateStr.split('-');
          if (parts.length == 3) {
            const months = {
              'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
              'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12
            };
            final day = int.parse(parts[0]);
            final month = months[parts[1]] ?? 1;
            final year = int.parse(parts[2]);
            final requestDateObj = DateTime(year, month, day);
            multipleDates = [requestDateObj];
          }
        }
      } catch (e) {
        debugPrint('Date parse error: $e');
      }
    }

    if (widget.record.time.isNotEmpty && widget.record.time != '-') {
      final timeParts = widget.record.time.split(' → ');
      if (timeParts.length == 2) {
        _parseTimeString(timeParts[0], true);
        _parseTimeString(timeParts[1], false);
      }
    }

    setState(() {
      selectedCompany = widget.record.companyName;
      selectedSupportType = widget.record.supportType;
      _purposeController.text = widget.record.purpose;
      _locationController.text = widget.record.comLocation;
      _existingAttachment = widget.record.attachment;
    });
  }

  void _parseTimeString(String timeStr, bool isStart) {
    try {
      final parts = timeStr.trim().split(' ');
      if (parts.length == 2) {
        final timeParts = parts[0].split(':');
        int hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        final period = parts[1];

        if (period == 'PM' && hour != 12) hour += 12;
        if (period == 'AM' && hour == 12) hour = 0;

        final time = TimeOfDay(hour: hour, minute: minute);
        if (isStart) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      }
    } catch (e) {
      debugPrint('Time parse error: $e');
    }
  }

  Future<void> _loadUserInfo() async {
    final data = await AuthService.getUserInfo();
    final token = await AuthService.getToken();

    String empId = '';
    String empName = '';
    String empPosition = '';

    if (token != null && token.isNotEmpty) {
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          String payload = parts[1].replaceAll('-', '+').replaceAll('_', '/');
          switch (payload.length % 4) {
            case 2:
              payload += '==';
              break;
            case 3:
              payload += '=';
              break;
          }
          final decoded = jsonDecode(utf8.decode(base64Decode(payload))) as Map<String, dynamic>;
          empId = decoded['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier']?.toString() ?? '';
          empName = decoded['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name']?.toString() ?? '';
        }
      } catch (e) {
        debugPrint('JWT decode error: $e');
      }
    }

    if (data != null) {
      final nameFromStore = data['UserName'] ?? data['username'] ?? data['fullName'] ?? data['EmpName'] ?? '';
      if (nameFromStore.toString().isNotEmpty) {
        empName = nameFromStore.toString();
      }
      if (empId.isEmpty) {
        empId = (data['EmpId'] ?? data['empId'] ?? data['UserId'] ?? '').toString();
      }
      empPosition = (data['Position'] ?? data['department'] ?? data['Role'] ?? '').toString();
    }

    if (mounted) {
      setState(() {
        _empId = empId;
        _empName = empName.isNotEmpty ? empName : widget.record.employeeName;
        _empPosition = empPosition;
        _isLoadingUser = false;
      });
    }
  }

  Future<void> _loadCompanies() async {
    setState(() => _isLoadingCompanies = true);
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/api/Master/User/GetAllCompanyList'),
        headers: {
          'Authorization': 'Bearer ${token ?? ''}',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _companies = data.map((e) => e as Map<String, dynamic>).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Load companies error: $e');
    } finally {
      if (mounted) setState(() => _isLoadingCompanies = false);
    }
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  String _formatTimeDisplay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  Future<void> _pickTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) _startTime = picked;
        else _endTime = picked;
      });
    }
  }

  Future<void> _updateRequest() async {
    if (selectedCompany == null) {
      _showError('Please select a company.');
      return;
    }
    if (_locationController.text.trim().isEmpty) {
      _showError('Please enter a location.');
      return;
    }
    if (selectedSupportType == null) {
      _showError('Please select a support type.');
      return;
    }
    if (multipleDates.isEmpty) {
      _showError('Please select at least one support date.');
      return;
    }
    if (_purposeController.text.trim().isEmpty) {
      _showError('Please enter a purpose.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final List<Map<String, dynamic>> dates = multipleDates.map((d) =>
      {"supportDate": DateTime.utc(d.year, d.month, d.day).toIso8601String()}
      ).toList();

      final selectedCom = _companies.firstWhere(
            (c) => (c['comName'] ?? c['companyName'] ?? c['name'] ?? '').toString() == selectedCompany,
        orElse: () => {},
      );
      final comId = selectedCom.isNotEmpty
          ? (selectedCom['comId'] ?? selectedCom['companyId'] ?? selectedCom['id'])
          : widget.record.companyId;

      String attachmentFileName = widget.record.attachment;
      String? attachmentBase64;

      if (_isAttachmentChanged) {
        if (_attachedFile != null) {
          final bytes = await _attachedFile!.readAsBytes();
          attachmentBase64 = base64Encode(bytes);
          attachmentFileName = _attachedFileName!;
        } else {
          attachmentFileName = '';
          attachmentBase64 = null;
        }
      }

      final body = {
        "empId": _empId,
        "empName": _empName,
        "comId": comId,
        "comName": selectedCompany,
        "comLocation": _locationController.text.trim(),
        "startTime": _formatTime(_startTime),
        "endTime": _formatTime(_endTime),
        "purpose": _purposeController.text.trim(),
        "supportType": selectedSupportType,
        "attachment": attachmentFileName,
        "attachmentInfo": attachmentBase64,
        "dates": dates,
      };

      debugPrint("=== UPDATE BODY === ${jsonEncode(body)}");

      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('$_baseUrl/api/OnsideSupport/Update${widget.record.id}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${token ?? ''}',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));

      debugPrint('Status: ${response.statusCode} | Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 204) {
        if (!mounted) return;
        _showSuccessDialog();
      } else {
        _showError('Update failed (${response.statusCode}).\n${response.body}');
      }
    } catch (e) {
      debugPrint("Update error: $e");
      _showError('Connection failed. Please check your network.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSuccessDialog() {
    // Build updated record BEFORE showing dialog
    final updatedRecord = OnsideSupportRecord(
      id: widget.record.id,
      requester: _empName.isNotEmpty ? _empName : widget.record.requester,
      position: _empPosition.isNotEmpty ? _empPosition : widget.record.position,
      department: widget.record.department,
      employeeName: _empName.isNotEmpty ? _empName : widget.record.employeeName,
      companyId: widget.record.companyId,
      companyName: selectedCompany ?? widget.record.companyName,
      comLocation: _locationController.text.trim().isNotEmpty
          ? _locationController.text.trim()
          : widget.record.comLocation,
      supportType: selectedSupportType ?? widget.record.supportType,
      periodRequest: _getPeriodRequest(),
      purpose: _purposeController.text.trim().isNotEmpty
          ? _purposeController.text.trim()
          : widget.record.purpose,
      status: widget.record.status,
      createdDate: widget.record.createdDate,
      requestDate: _formatDateRange(),
      startDate: _formatDate(multipleDates.isNotEmpty ? multipleDates.first : DateTime.now()),
      endDate: _formatDate(multipleDates.isNotEmpty ? multipleDates.last : DateTime.now()),
      startTime: _formatTime(_startTime),
      endTime: _formatTime(_endTime),
      time: '${_formatTimeDisplay(_startTime)} → ${_formatTimeDisplay(_endTime)}',
      attachment: _isAttachmentChanged ? (_attachedFileName ?? '') : widget.record.attachment,
      supportDates: multipleDates.map((d) => '${d.day.toString().padLeft(2, '0')}-${_monthAbbr(d.month)}-${d.year}').toList(),
      empId: _empId,
      clientCompany: selectedCompany ?? widget.record.clientCompany,
    );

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
            const Text('Successfully Updated!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text('Your onsite support request has been updated successfully.',
                style: TextStyle(fontSize: 13, color: Colors.black54),
                textAlign: TextAlign.center),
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
                  // ✅ Fix: Use addPostFrameCallback to avoid navigator lock
                  Navigator.of(dialogContext).pop(); // Close dialog
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      Navigator.of(context).pop(updatedRecord); // Close edit page
                    }
                  });
                },
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPeriodRequest() {
    if (multipleDates.isEmpty) return widget.record.periodRequest;
    if (multipleDates.length == 1) {
      return _formatDate(multipleDates.first);
    }
    return '${_formatDate(multipleDates.first)} → ${_formatDate(multipleDates.last)}';
  }

  String _formatDateRange() {
    if (multipleDates.isEmpty) return widget.record.requestDate;
    if (multipleDates.length == 1) {
      return _formatDate(multipleDates.first);
    }
    return '${_formatDate(multipleDates.first)} → ${_formatDate(multipleDates.last)}';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}-${_monthAbbr(date.month)}-${date.year}';
  }

  String _monthAbbr(int m) => const [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ][m];

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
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
                  child: Icon(Icons.camera_alt_outlined, color: Color(0xFF1A73E8)),
                ),
                title: const Text('Take Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                      source: ImageSource.camera, imageQuality: 80);
                  if (image != null) {
                    setState(() {
                      _attachedFile = File(image.path);
                      _attachedFileName = image.name;
                      _isAttachmentChanged = true;
                    });
                  }
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.photo_library_outlined, color: Color(0xFF43A047)),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                      source: ImageSource.gallery, imageQuality: 80);
                  if (image != null) {
                    setState(() {
                      _attachedFile = File(image.path);
                      _attachedFileName = image.name;
                      _isAttachmentChanged = true;
                    });
                  }
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF3E0),
                  child: Icon(Icons.insert_drive_file_outlined, color: Color(0xFFFB8C00)),
                ),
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
                      _isAttachmentChanged = true;
                    });
                  }
                },
              ),
              if (_attachedFileName != null)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFEBEE),
                    child: Icon(Icons.delete_outline, color: Colors.red),
                  ),
                  title: const Text('Remove Attachment',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _attachedFile = null;
                      _attachedFileName = null;
                      _isAttachmentChanged = true;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, String type) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
      initialDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (type == 'start') rangeStart = picked;
        if (type == 'end') rangeEnd = picked;
      });
    }
  }

  String _formatDateDisplay(DateTime? date) {
    if (date == null) return "DD-MM-YYYY";
    return "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}";
  }

  List<String> get _companyNames => _companies
      .map((c) => (c['comName'] ?? c['companyName'] ?? c['name'] ?? '').toString())
      .where((name) => name.isNotEmpty)
      .toList();

  Widget _buildUserInfoCard() {
    return _sectionCard(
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
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0x1F1A73E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: _primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _isLoadingUser
                  ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: 130,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 12,
                    width: 90,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _empName.isNotEmpty ? _empName : 'Employee',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _empPosition.isNotEmpty ? _empPosition : 'Staff',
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
                'Editing',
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
    );
  }

  Widget _buildInlineCalendar() {
    final year = _calendarMonth.year;
    final month = _calendarMonth.month;
    final today = DateTime.now();

    final firstOfMonth = DateTime(year, month, 1);
    final startWeekday = firstOfMonth.weekday % 7;
    final firstCell = firstOfMonth.subtract(Duration(days: startWeekday));
    const totalCells = 42;
    final List<DateTime> cells = List.generate(totalCells, (i) => firstCell.add(Duration(days: i)));

    const headers = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const monthNames = [
      '',
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(Icons.chevron_left, color: Colors.grey.shade700),
              onPressed: () => setState(() => _calendarMonth = DateTime(year, month - 1)),
            ),
            Text(
              '${monthNames[month]}  $year',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
            ),
            IconButton(
              icon: Icon(Icons.chevron_right, color: Colors.grey.shade700),
              onPressed: () => setState(() => _calendarMonth = DateTime(year, month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: headers.map((h) => Expanded(
            child: Center(
              child: Text(h,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
            ),
          )).toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 2,
            crossAxisSpacing: 0,
            childAspectRatio: 1,
          ),
          itemCount: totalCells,
          itemBuilder: (context, index) {
            final date = cells[index];
            final inCurrentMonth = date.month == month;
            final isToday = date.year == today.year &&
                date.month == today.month &&
                date.day == today.day;
            final isSelected = multipleDates.any((d) =>
            d.year == date.year &&
                d.month == date.month &&
                d.day == date.day);

            return GestureDetector(
              onTap: () => setState(() {
                if (isSelected) {
                  multipleDates.removeWhere((d) =>
                  d.year == date.year &&
                      d.month == date.month &&
                      d.day == date.day);
                } else {
                  multipleDates.add(DateTime(date.year, date.month, date.day));
                  multipleDates.sort();
                }
              }),
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? _primary : Colors.transparent,
                    border: isToday && !isSelected
                        ? Border.all(color: Colors.grey.shade400, width: 1.5)
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w400,
                        color: isSelected
                            ? Colors.white
                            : inCurrentMonth
                            ? Colors.black87
                            : Colors.grey.shade400,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF29ABE2),
      appBar: AppBar(
        backgroundColor: const Color(0xFF29ABE2),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              MainTabController.of(context)?.switchTab(0);
            }
          },
        ),
        title: const Text(
          'ONSIDE SUPPORT - EDIT',
          style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
            onPressed: () => MainTabController.of(context)?.switchTab(0),
          ),
        ],
      ),
      body: SafeArea(
        top: true,
        bottom: false,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: Container(
            color: Colors.white,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildUserInfoCard(),
                  const SizedBox(height: 14),
                  _sectionCard(
                    title: "Request Info",
                    icon: Icons.info_outline,
                    color: _primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel("Request Date", Icons.calendar_month_outlined),
                        const SizedBox(height: 6),
                        Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: _inputDecoration(readOnly: true),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 16, color: Colors.grey.shade400),
                              const SizedBox(width: 8),
                              Text(_formatDateDisplay(requestDate),
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF1A1A2E))),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                    color: _primary.withAlpha(20),
                                    borderRadius: BorderRadius.circular(6)),
                                child: Text('Today',
                                    style: TextStyle(fontSize: 11, color: _primary, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel("Company", Icons.business_outlined),
                                  const SizedBox(height: 6),
                                  _isLoadingCompanies
                                      ? Container(
                                    height: 46,
                                    decoration: _inputDecoration(),
                                    child: const Center(
                                        child: SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(strokeWidth: 2))),
                                  )
                                      : _dropdownBox(
                                    hint: "Select company",
                                    value: selectedCompany,
                                    items: _companyNames,
                                    onChanged: (v) => setState(() => selectedCompany = v),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel("Location", Icons.location_on_outlined),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 46,
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: _inputDecoration(),
                                    child: Row(
                                      children: [
                                        Icon(Icons.location_on_outlined,
                                            size: 16, color: Colors.grey.shade400),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: TextField(
                                            controller: _locationController,
                                            style: const TextStyle(fontSize: 12),
                                            decoration: InputDecoration(
                                              hintText: "Enter location...",
                                              hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                                              border: InputBorder.none,
                                              isDense: true,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel("Start Time", Icons.access_time_outlined),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () => _pickTime(context, true),
                                    child: Container(
                                      height: 46,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: _inputDecoration(),
                                      child: Row(
                                        children: [
                                          Icon(Icons.access_time, size: 16, color: Colors.grey.shade400),
                                          const SizedBox(width: 8),
                                          Text(_formatTimeDisplay(_startTime),
                                              style: const TextStyle(fontSize: 12, color: Color(0xFF1A1A2E))),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel("End Time", Icons.access_time_outlined),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () => _pickTime(context, false),
                                    child: Container(
                                      height: 46,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: _inputDecoration(),
                                      child: Row(
                                        children: [
                                          Icon(Icons.access_time, size: 16, color: Colors.grey.shade400),
                                          const SizedBox(width: 8),
                                          Text(_formatTimeDisplay(_endTime),
                                              style: const TextStyle(fontSize: 12, color: Color(0xFF1A1A2E))),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _sectionCard(
                    title: "Support Date(s)",
                    icon: Icons.date_range_outlined,
                    color: const Color(0xFF00897B),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 14),
                        _fieldLabel("Support Type", Icons.support_outlined),
                        const SizedBox(height: 6),
                        _dropdownBox(
                          hint: "Select type",
                          value: selectedSupportType,
                          items: const [
                            "BBP", "Client Meeting", "Data Migration",
                            "Go-Live", "Installation", "Kick-of Meeting",
                            "SIT(System Integration Testing)",
                            "System Setup", "Technical", "Training",
                            "UAT(User Acceptance Testing)", "Other",
                          ],
                          onChanged: (v) => setState(() => selectedSupportType = v),
                        ),
                        const SizedBox(height: 14),
                        _fieldLabel("Select Date", Icons.today_outlined),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () => setState(() => _showCalendar = !_showCalendar),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: multipleDates.isEmpty ? 46 : null,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: multipleDates.isNotEmpty ? _primary.withAlpha(10) : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: multipleDates.isNotEmpty ? _primary.withAlpha(102) : Colors.grey.shade200,
                                width: multipleDates.isNotEmpty ? 1.5 : 1.0,
                              ),
                            ),
                            child: multipleDates.isEmpty
                                ? Row(
                              children: [
                                Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey.shade400),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text("DD-MM-YYYY",
                                      style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
                                ),
                                Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Colors.grey.shade400),
                              ],
                            )
                                : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.calendar_today_outlined, size: 16, color: _primary),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${multipleDates.length} date${multipleDates.length > 1 ? "s" : ""} selected',
                                      style: TextStyle(fontSize: 12, color: _primary, fontWeight: FontWeight.w600),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      _showCalendar ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                      size: 18,
                                      color: _primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: multipleDates.map((date) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _primary,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _formatDate(date),
                                      style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                  )).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_showCalendar) ...[
                          const SizedBox(height: 10),
                          _buildInlineCalendar(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _sectionCard(
                    title: "Additional Info",
                    icon: Icons.notes_outlined,
                    color: const Color(0xFF8E24AA),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel("Purpose", Icons.notes_outlined),
                        const SizedBox(height: 6),
                        Container(
                          height: 100,
                          padding: const EdgeInsets.all(12),
                          decoration: _inputDecoration(),
                          child: TextField(
                            controller: _purposeController,
                            maxLines: null,
                            decoration: InputDecoration(
                              hintText: "Describe the purpose...",
                              hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _fieldLabel("Attachment (Optional)", Icons.attach_file_outlined),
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
                                  _attachedFileName != null || (_existingAttachment != null && _existingAttachment!.isNotEmpty)
                                      ? Icons.check_circle_outline
                                      : Icons.upload_file_outlined,
                                  size: 18,
                                  color: _attachedFileName != null || (_existingAttachment != null && _existingAttachment!.isNotEmpty)
                                      ? Colors.green
                                      : Colors.grey.shade500,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _attachedFileName ?? (_existingAttachment ?? "Choose file or photo..."),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _attachedFileName != null || (_existingAttachment != null && _existingAttachment!.isNotEmpty)
                                          ? Colors.black87
                                          : Colors.grey.shade400,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                      color: _primary.withAlpha(20),
                                      borderRadius: BorderRadius.circular(6)),
                                  child: Text(
                                    _attachedFileName != null || (_existingAttachment != null && _existingAttachment!.isNotEmpty)
                                        ? "Change"
                                        : "Browse",
                                    style: TextStyle(fontSize: 12, color: _primary, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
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
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover),
                          ),
                        ],
                        const SizedBox(height: 20),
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
                            onPressed: _isSubmitting ? null : _updateRequest,
                            child: _isSubmitting
                                ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.update_outlined, size: 18),
                                SizedBox(width: 8),
                                Text("Update Request",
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
    );
  }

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
          BoxShadow(
              color: Colors.black.withAlpha(51),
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
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14)),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(title,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: color)),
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
        Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700)),
      ],
    );
  }

  Widget _dropdownBox({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return GestureDetector(
      onTap: () => _showCustomDropdown(
          hint: hint, value: value, items: items, onChanged: onChanged),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: value != null ? _primary.withAlpha(10) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: value != null ? _primary.withAlpha(102) : Colors.grey.shade200,
            width: value != null ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value ?? hint,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: value != null ? FontWeight.w500 : FontWeight.w400,
                  color: value != null ? const Color(0xFF1A1A2E) : Colors.grey.shade400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: value != null ? _primary.withAlpha(26) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(Icons.keyboard_arrow_down_rounded,
                  size: 18, color: value != null ? _primary : Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setInner) {
            final filtered = items
                .where((item) => item.toLowerCase().contains(searchQuery.toLowerCase()))
                .toList();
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
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2))),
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
                              borderRadius: BorderRadius.circular(8)),
                          child: Icon(Icons.list_alt_rounded, color: _primary, size: 17),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text('Select $hint',
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1A2E)))),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8)),
                            child: Icon(Icons.close_rounded, size: 16, color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (items.length > 5) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200)),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, size: 17, color: Colors.grey.shade400),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                onChanged: (q) => setInner(() => searchQuery = q),
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  hintText: 'Search...',
                                  hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Divider(height: 1, color: Colors.grey.shade100),
                  Flexible(
                    child: filtered.isEmpty
                        ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, size: 36, color: Colors.grey.shade300),
                          const SizedBox(height: 8),
                          Text('No results found',
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                        ],
                      ),
                    )
                        : ListView.builder(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isSelected = item == value;
                        return InkWell(
                          onTap: () {
                            onChanged(item);
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                            color: isSelected ? _primary.withAlpha(13) : Colors.transparent,
                            child: Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: isSelected ? _primary : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: isSelected
                                      ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                                      : Center(
                                      child: Text('${index + 1}',
                                          style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey.shade500))),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(item,
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                          color: isSelected ? _primary : const Color(0xFF2D2D2D))),
                                ),
                                if (isSelected)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                        color: _primary.withAlpha(26),
                                        borderRadius: BorderRadius.circular(6)),
                                    child: Text('Selected',
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _primary)),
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

  BoxDecoration _inputDecoration({bool readOnly = false}) {
    return BoxDecoration(
      color: readOnly ? const Color(0xFFF5F5F5) : Colors.grey.shade50,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: readOnly ? Colors.grey.shade300 : Colors.grey.shade200),
    );
  }
}