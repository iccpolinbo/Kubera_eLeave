import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/Drawer_menu_page/e_request/onside_report_page/onside_report_page.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../profile_page/profile_page.dart';
import '../../../widgets/alert/alert.dart';
import '../../../widgets/button_navigator_bar/button_navigator_bar.dart';

class OnsideRequestPage extends StatefulWidget {
  const OnsideRequestPage({super.key});

  @override
  State<OnsideRequestPage> createState() => _OnsideRequestPageState();
}

class _OnsideRequestPageState extends State<OnsideRequestPage> {
  static const Color _primary = Color(0xFF1A73E8);

  bool isMultiple = true;
  DateTime? requestDate;
  DateTime? rangeStart;
  DateTime? rangeEnd;
  String? selectedCompany;
  String? selectedSupportType;
  List<DateTime> multipleDates = [];
  int _currentNavIndex = 1;

  Future<void> _pickDate(BuildContext context, String type) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      setState(() {
        if (type == 'request') requestDate = picked;
        if (type == 'start') rangeStart = picked;
        if (type == 'end') rangeEnd = picked;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "DD-MM-YYYY";
    return "${date.day.toString().padLeft(2, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    int _currentIndex=1;
    return BodyPage(
      title: const Center(
        child: Text(
          'ONSIDE SUPPORT - REQUEST',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_)
        =>HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home, color: Colors.white, size: 20),
          onPressed: () => Navigator.push(context,MaterialPageRoute(builder: (_)
          =>HomePage())),
        ),

      ],
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() => _currentNavIndex = index);

          switch (index) {
            case 0: // Home
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
              );
              break;

            case 1: // Onside Request (this page)
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OnsideRequestPage()),
              );
              break;

            case 2: // Onside Report
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OnsideReportPage()),
              );
              break;

            case 3: // Profile
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
              break;
          }
        },
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// REQUEST INFO CARD
            _sectionCard(
              title: "Request Info",
              icon: Icons.info_outline,
              color: _primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel("Request Date", Icons.calendar_month_outlined),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => _pickDate(context, 'request'),
                    child: _inputBox(
                      text: _formatDate(requestDate),
                      hasValue: requestDate != null,
                      icon: Icons.calendar_today_outlined,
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
                            _dropdownBox(
                              hint: "Select company",
                              value: selectedCompany,
                              items: ["Company A", "Company B", "Company C"],
                              onChanged: (v) =>
                                  setState(() => selectedCompany = v),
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
                            _inputBox(
                              text: "Company Location",
                              hasValue: false,
                              icon: Icons.location_on_outlined,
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

            /// SUPPORT DATE CARD
            _sectionCard(
              title: "Support Date(s)",
              icon: Icons.date_range_outlined,
              color: const Color(0xFF00897B),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// Toggle
                  Row(
                    children: [
                      _toggleButton("Multiple", true),
                      const SizedBox(width: 8),
                      _toggleButton("Range", false),
                    ],
                  ),

                  const SizedBox(height: 14),

                  /// Support Type
                  _fieldLabel("Support Type", Icons.support_outlined),
                  const SizedBox(height: 6),
                  _dropdownBox(
                    hint: "Select type",
                    value: selectedSupportType,
                    items: ["On-site", "Remote", "Hybrid"],
                    onChanged: (v) =>
                        setState(() => selectedSupportType = v),
                  ),

                  const SizedBox(height: 14),

                  /// MULTIPLE MODE
                  if (isMultiple) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel("Select Date", Icons.today_outlined),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    firstDate: DateTime(2024),
                                    lastDate: DateTime(2027),
                                  );
                                  if (picked != null &&
                                      !multipleDates.any((d) =>
                                      d.year == picked.year &&
                                          d.month == picked.month &&
                                          d.day == picked.day)) {
                                    setState(() {
                                      multipleDates.add(picked);
                                      multipleDates.sort();
                                    });
                                  }
                                },
                                child: _inputBox(
                                  text: multipleDates.isEmpty
                                      ? "DD-MM-YYYY"
                                      : "Add more dates...",
                                  hasValue: multipleDates.isNotEmpty,
                                  icon: Icons.calendar_today_outlined, // ✅ same as range
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    /// Selected chips
                    if (multipleDates.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: multipleDates.map((date) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: _primary.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatDate(date),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF1A73E8),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => multipleDates.remove(date)),
                                  child: const Icon(Icons.close,
                                      size: 14, color: Color(0xFF1A73E8)),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${multipleDates.length} date(s) selected",
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ],




                  /// RANGE MODE
                  if (!isMultiple) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel("Start Date", Icons.today_outlined),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => _pickDate(context, 'start'),
                                child: _inputBox(
                                  text: _formatDate(rangeStart),
                                  hasValue: rangeStart != null,
                                  icon: Icons.calendar_today_outlined,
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
                              _fieldLabel("End Date", Icons.event_outlined),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => _pickDate(context, 'end'),
                                child: _inputBox(
                                  text: _formatDate(rangeEnd),
                                  hasValue: rangeEnd != null,
                                  icon: Icons.calendar_today_outlined,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    /// Range summary
                    if (rangeStart != null && rangeEnd != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00897B).withOpacity(0.07),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFF00897B).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                size: 16, color: Color(0xFF00897B)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "${rangeEnd!.difference(rangeStart!).inDays + 1} days selected "
                                    "(${_formatDate(rangeStart)} → ${_formatDate(rangeEnd)})",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF00897B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),

            /// ADDITIONAL INFO CARD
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
                      maxLines: null,
                      decoration: InputDecoration(
                        hintText: "Describe the purpose...",
                        hintStyle: TextStyle(
                            fontSize: 13, color: Colors.grey.shade400),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  _fieldLabel(
                      "Attachment (Optional)", Icons.attach_file_outlined),
                  const SizedBox(height: 6),
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: _inputDecoration(),
                    child: Row(
                      children: [
                        Icon(Icons.upload_file_outlined,
                            size: 18, color: Colors.grey.shade500),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Choose file...",
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey.shade400),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "Browse",
                            style: TextStyle(
                              fontSize: 12,
                              color: _primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    AppAlert.show(              // ✅ add this
                      context,
                      type: AlertType.success,
                      message: 'Your request has been submitted successfully!',
                    );
                  },
                  child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                      Icon(Icons.send_outlined, size: 18),
                  SizedBox(width: 8),
                  Text(
                    "Submit Request",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _inputBox({
    required String text,
    required bool hasValue,
    IconData? icon,
  }) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _inputDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: hasValue ? const Color(0xFF1A1A2E) : Colors.grey.shade400,
              ),
            ),
          ),
          if (icon != null)
            Icon(icon, size: 16, color: Colors.grey.shade400),
        ],
      ),
    );
  }

  Widget _dropdownBox({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _inputDecoration(),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
          icon: Icon(Icons.keyboard_arrow_down,
              size: 18, color: Colors.grey.shade400),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _toggleButton(String text, bool value) {
    final isActive = isMultiple == value;
    return GestureDetector(
      onTap: () => setState(() => isMultiple = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? _primary : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? _primary : Colors.grey.shade300,
          ),
          boxShadow: isActive
              ? [
            BoxShadow(
              color: _primary.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ]
              : [],
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  BoxDecoration _inputDecoration() {
    return BoxDecoration(
      color: Colors.grey.shade50,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.grey.shade200),
    );
  }
}