import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart';

class UserInformationPage extends StatefulWidget {
  const UserInformationPage({super.key});

  @override
  State<UserInformationPage> createState() => _UserInformationPageState();
}

class _UserInformationPageState extends State<UserInformationPage> {
  int currentPage = 1;
  int totalPages = 1;

  String? selectedDepartment;
  String? selectedPosition;
  String searchQuery = '';

  final List<Map<String, dynamic>> users = [
    {
      'name': 'Bo Polin',
      'initials': 'BP',
      'role': 'Developer | Developer',
      'email': 'bopolin3@gmail.com',
      'username': 'BoPolin',
      'position': 'Developer',
      'locked': 'No',
      'superuser': 'No',
      'createDate': '17-Mar-2026',
      'expanded': false,
    },
    {
      'name': 'Srey Leak',
      'initials': 'SL',
      'role': 'HR | Manager',
      'email': 'sreyleak@gmail.com',
      'username': 'SreyLeak',
      'position': 'Manager',
      'locked': 'No',
      'superuser': 'No',
      'createDate': '01-Jan-2026',
      'expanded': false,
    },
    {
      'name': 'Dara Chan',
      'initials': 'DC',
      'role': 'Finance | Accountant',
      'email': 'darachan@gmail.com',
      'username': 'DaraChan',
      'position': 'Accountant',
      'locked': 'Yes',
      'superuser': 'No',
      'createDate': '15-Feb-2026',
      'expanded': false,
    },
    {
      'name': 'Kosal Meng',
      'initials': 'KM',
      'role': 'IT | Developer',
      'email': 'kosalmeng@gmail.com',
      'username': 'KosalMeng',
      'position': 'Developer',
      'locked': 'No',
      'superuser': 'Yes',
      'createDate': '10-Mar-2026',
      'expanded': false,
    },
    {
      'name': 'Pisey Nou',
      'initials': 'PN',
      'role': 'IT | Designer',
      'email': 'pisenou@gmail.com',
      'username': 'PiseyNou',
      'position': 'Designer',
      'locked': 'No',
      'superuser': 'No',
      'createDate': '20-Mar-2026',
      'expanded': false,
    },
    {
      'name': 'Ratana Sok',
      'initials': 'RS',
      'role': 'HR | Recruiter',
      'email': 'ratanasok@gmail.com',
      'username': 'RatanaSok',
      'position': 'Recruiter',
      'locked': 'No',
      'superuser': 'No',
      'createDate': '05-Apr-2026',
      'expanded': false,
    },
    {
      'name': 'Vanna Keo',
      'initials': 'VK',
      'role': 'Finance | Analyst',
      'email': 'vannakeo@gmail.com',
      'username': 'VannaKeo',
      'position': 'Analyst',
      'locked': 'Yes',
      'superuser': 'No',
      'createDate': '12-Apr-2026',
      'expanded': false,
    },
  ];

  // ─── Change Password Dialog ────────────────────────────────────────────────
  void _showChangePasswordDialog(Map<String, dynamic> user) {
    bool resetPassword = false;
    bool setETicketUser = true;
    bool showNewPassword = false;
    bool showConfirmPassword = false;

    final eTicketController =
    TextEditingController(text: 'ICC${user['username']}');
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ── Header ────────────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                        child: Row(
                          children: [
                            const Icon(Icons.manage_accounts,
                                color: Color(0xFF1A73E8), size: 22),
                            const SizedBox(width: 8),
                            const Text(
                              'Change Password',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A73E8),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.close,
                                  color: Colors.grey, size: 20),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                      ),

                      const Divider(height: 1),

                      // ── Body ──────────────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Full Name
                            _dialogLabel('Full Name'),
                            const SizedBox(height: 6),
                            _readOnlyField(user['name']),

                            const SizedBox(height: 14),

                            // User Name
                            _dialogLabel('User Name'),
                            const SizedBox(height: 6),
                            _readOnlyField(user['username']),

                            const SizedBox(height: 14),

                            // Position
                            _dialogLabel('Position'),
                            const SizedBox(height: 6),
                            _readOnlyField(user['position'] ?? ''),

                            const SizedBox(height: 16),

                            // ── Reset Password checkbox (now enabled) ────────
                            Row(
                              children: [
                                Checkbox(
                                  value: resetPassword,
                                  activeColor: const Color(0xFF1A73E8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  onChanged: (v) {
                                    setDialogState(() {
                                      resetPassword = v ?? false;
                                      // Clear fields when unchecked
                                      if (!resetPassword) {
                                        newPasswordController.clear();
                                        confirmPasswordController.clear();
                                      }
                                    });
                                  },
                                ),
                                const Text(
                                  'Reset Password',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ],
                            ),

                            // ── New / Confirm Password fields (visible when ticked) ──
                            if (resetPassword) ...[
                              const SizedBox(height: 4),
                              // New Password
                              _dialogLabel('New Password'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: newPasswordController,
                                obscureText: !showNewPassword,
                                style: const TextStyle(fontSize: 13),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Please enter a new password';
                                  }
                                  if (v.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  hintText: 'Enter new password',
                                  hintStyle: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade400),
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      showNewPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 18,
                                      color: Colors.grey.shade500,
                                    ),
                                    onPressed: () => setDialogState(
                                            () => showNewPassword =
                                        !showNewPassword),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: Colors.grey.shade300),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                        color: Color(0xFF1A73E8),
                                        width: 1.5),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                        color: Colors.red, width: 1.2),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                        color: Colors.red, width: 1.5),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Confirm Password
                              _dialogLabel('Confirm Password'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: confirmPasswordController,
                                obscureText: !showConfirmPassword,
                                style: const TextStyle(fontSize: 13),
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Please confirm your password';
                                  }
                                  if (v != newPasswordController.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  hintText: 'Re-enter new password',
                                  hintStyle: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade400),
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      showConfirmPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 18,
                                      color: Colors.grey.shade500,
                                    ),
                                    onPressed: () => setDialogState(
                                            () => showConfirmPassword =
                                        !showConfirmPassword),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: Colors.grey.shade300),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                        color: Color(0xFF1A73E8),
                                        width: 1.5),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                        color: Colors.red, width: 1.2),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                        color: Colors.red, width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],

                            Divider(color: Colors.grey.shade200, height: 20),

                            // ── Set eTicket User checkbox ─────────────────────
                            Row(
                              children: [
                                Checkbox(
                                  value: setETicketUser,
                                  activeColor: const Color(0xFF1A73E8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  onChanged: (v) {
                                    setDialogState(
                                            () => setETicketUser = v ?? false);
                                  },
                                ),
                                const Text(
                                  'Set eTicket User',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A1A2E),
                                  ),
                                ),
                              ],
                            ),

                            if (setETicketUser) ...[
                              const SizedBox(height: 8),
                              _dialogLabel('eTicket User'),
                              const SizedBox(height: 6),
                              TextField(
                                controller: eTicketController,
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: Colors.grey.shade300),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                        color: Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                        color: Color(0xFF1A73E8),
                                        width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'This username will be used to log in to the eLeave system. Please ensure it matches the credentials used in the eTicket portal.',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // ── Footer buttons ─────────────────────────────────────
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Save
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: Color(0xFF1A73E8)),
                                foregroundColor: const Color(0xFF1A73E8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 10),
                              ),
                              onPressed: () {
                                // Validate only if reset password is ticked
                                if (resetPassword) {
                                  if (!formKey.currentState!.validate()) {
                                    return; // stop if validation fails
                                  }
                                }
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(resetPassword
                                        ? 'Password reset successfully for ${user['name']}'
                                        : 'Saved successfully'),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor:
                                    const Color(0xFF1A73E8),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.save, size: 16),
                              label: const Text('Save',
                                  style: TextStyle(fontSize: 13)),
                            ),
                            const SizedBox(width: 10),
                            // Cancel
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side:
                                const BorderSide(color: Colors.red),
                                foregroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 10),
                              ),
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Cancel',
                                  style: TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _dialogLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Color(0xFF1A1A2E),
    ),
  );

  Widget _readOnlyField(String value) => Container(
    width: double.infinity,
    padding:
    const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Text(
      value,
      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
    ),
  );

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'USER INFORMATION',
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
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => HomePage())),
        ),
      ],
      child: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// FILTER ROW
                    Row(
                      children: [
                        Expanded(
                          child: _dropdownFilter(
                            "Department",
                            selectedDepartment,
                            ["HR", "IT", "Finance"],
                                (v) => setState(() => selectedDepartment = v),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _dropdownFilter(
                            "Position",
                            selectedPosition,
                            ["Developer", "Manager", "Designer"],
                                (v) => setState(() => selectedPosition = v),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    /// SEARCH ROW
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Spacer(),
                        SizedBox(
                          width: 325,
                          height: 42,
                          child: TextField(
                            onChanged: (v) => setState(() => searchQuery = v),
                            decoration: InputDecoration(
                              hintText: 'Search...',
                              hintStyle: TextStyle(
                                  fontSize: 13, color: Colors.grey.shade400),
                              prefixIcon: Icon(Icons.search,
                                  size: 18, color: Colors.grey.shade400),
                              filled: true,
                              fillColor: Colors.white,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 75, vertical: 11),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                BorderSide(color: Colors.grey.shade200),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                BorderSide(color: Colors.grey.shade200),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: Color(0xFF1A73E8), width: 1.5),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    /// USER LIST
                    ...users.asMap().entries.map((entry) {
                      final index = entry.key;
                      final user = entry.value;
                      return _userCard(index, user);
                    }),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            /// PAGINATION — fixed at bottom, outside scroll
            _buildPagination(),
          ],
        ),
      ),
    );
  }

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

  // ─── User Card ─────────────────────────────────────────────────────────────
  Widget _userCard(int index, Map<String, dynamic> user) {
    final bool expanded = user['expanded'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          /// HEADER ROW
          Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user['initials'],
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name & Role
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user['role'],
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),

                // Expand Arrow
                GestureDetector(
                  onTap: () {
                    setState(() {
                      users[index]['expanded'] = !expanded;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.grey.shade600,
                      size: 20,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // ── Change Password Button ──────────────────────────────
                Tooltip(
                  message: 'Change Password',
                  preferBelow: false,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  textStyle: const TextStyle(
                      fontSize: 11, color: Colors.white),
                  child: GestureDetector(
                    onTap: () => _showChangePasswordDialog(user),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A73E8), Color(0xFF0D5BBD)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1A73E8).withOpacity(0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.key_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// EXPANDED DETAILS
          if (expanded) ...[
            Divider(height: 1, color: Colors.grey.shade100),
            _infoRow(Icons.email_outlined, "E-mail", user['email']),
            Divider(height: 1, color: Colors.grey.shade100),
            _infoRow(Icons.person_outline, "User Name", user['username']),
            Divider(height: 1, color: Colors.grey.shade100),
            _infoRow(Icons.lock_outline, "Locked", user['locked']),
            Divider(height: 1, color: Colors.grey.shade100),
            _infoRow(
                Icons.verified_user_outlined, "Superuser", user['superuser']),
            Divider(height: 1, color: Colors.grey.shade100),
            _infoRow(Icons.calendar_today_outlined, "Create Date",
                user['createDate']),
          ],
        ],
      ),
    );
  }

  // ─── Info Row ──────────────────────────────────────────────────────────────
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1A1A2E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  // ─── Dropdown Filter ───────────────────────────────────────────────────────
  Widget _dropdownFilter(
      String label,
      String? value,
      List<String> items,
      ValueChanged<String?> onChanged,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        hint: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        underline: const SizedBox(),
        icon: Icon(Icons.keyboard_arrow_down,
            size: 18, color: Colors.grey.shade500),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

}