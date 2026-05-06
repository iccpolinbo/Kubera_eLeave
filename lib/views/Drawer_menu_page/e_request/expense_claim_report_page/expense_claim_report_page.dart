import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';
import '../../../widgets/pagination/pagination.dart';

class ExpenseClaimReportPage extends StatefulWidget {
  const ExpenseClaimReportPage({super.key});

  @override
  State<ExpenseClaimReportPage> createState() => _ExpenseClaimReportPageState();
}

class _ExpenseClaimReportPageState extends State<ExpenseClaimReportPage> {
  static const Color primaryBlue = Color(0xFF29ABE2);
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color borderLight = Color(0xFFE2E8F0);

  int _currentPage = 1;
  static const int _totalPages = 5;

  String selectedBranch = 'Bo Polin';
  String selectedDepartment = 'All';
  String selectedYear = '2026';
  String selectedMonth = 'May';
  String selectedStatus = 'Pending';
  String selectedPayment = 'All';
  String searchQuery = '';

  // FIXED: Moved list to class level so data persists when setState is called
  final List<ExpenseClaim> _claims = [
    ExpenseClaim(
        id: 'EXP-0001',
        requestDate: '12 May 2026',
        expenseDate: '10 May 2026',
        amount: 560.00,
        employee: 'John Smith',
        position: 'Manager',
        type: 'Travel',
        description: 'Flight Ticket',
        vatStatus: 'Included',
        paymentStatus: 'Paid',
        claimStatus: 'Pending'),
    ExpenseClaim(
        id: 'EXP-0002',
        requestDate: '10 May 2026',
        expenseDate: '09 May 2026',
        amount: 120.50,
        employee: 'Sarah Johnson',
        position: 'Accountant',
        type: 'Office',
        description: 'Stationery',
        vatStatus: 'Excluded',
        paymentStatus: 'Unpaid',
        claimStatus: 'Pending'),
  ];

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'EXPENSE CLAIM REPORT',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.8),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomePage())),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_filled, color: Colors.white, size: 22),
          onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomePage()), (r) => false),
        ),
        const SizedBox(width: 8),
      ],
      child: Column(
        children: [
          _buildFiltersSection(),
          Expanded(child: _buildClaimsList()),
          _buildPagination(),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLight),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildFilterBox('Branch', selectedBranch, ['Bo Polin', 'Sara Kim', 'James Lee', 'All'])),
              const SizedBox(width: 10),
              Expanded(child: _buildFilterBox('Department', selectedDepartment, ['All', 'Technical', 'Sales', 'HR', 'IT'])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildFilterBox('Year', selectedYear, ['2024', '2025', '2026', '2027'])),
              const SizedBox(width: 10),
              Expanded(child: _buildFilterBox('Month', selectedMonth, ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildFilterBox('Status', selectedStatus, ['All', 'Pending', 'Approved', 'Rejected'])),
              const SizedBox(width: 10),
              Expanded(child: _buildFilterBox('Payment', selectedPayment, ['All', 'Paid', 'Unpaid'])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBox(String label, String value, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
        const SizedBox(height: 5),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderLight),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey),
              style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w500),
              items: options.map((String option) => DropdownMenuItem(value: option, child: Text(option))).toList(),
              onChanged: (newValue) {
                setState(() {
                  if (label == 'Branch') selectedBranch = newValue!;
                  if (label == 'Department') selectedDepartment = newValue!;
                  if (label == 'Year') selectedYear = newValue!;
                  if (label == 'Month') selectedMonth = newValue!;
                  if (label == 'Status') selectedStatus = newValue!;
                  if (label == 'Payment') selectedPayment = newValue!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderLight),
      ),
      child: TextField(
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, size: 18, color: primaryBlue),
          hintText: "Search records...",
          hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
        onChanged: (value) => setState(() => searchQuery = value),
      ),
    );
  }

  Widget _buildClaimsList() {
    final filtered = _claims.where((c) => searchQuery.isEmpty || c.id.toLowerCase().contains(searchQuery.toLowerCase()) || c.employee.toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) => _buildClaimCard(filtered[index]),
    );
  }

  Widget _buildClaimCard(ExpenseClaim claim) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderLight),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: InkWell(
        onTap: () => _showClaimDetailDialog(claim),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(claim.id, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: primaryBlue)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: claim.statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(claim.claimStatus.toUpperCase(), style: TextStyle(color: claim.statusColor, fontWeight: FontWeight.w900, fontSize: 10)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(radius: 18, backgroundColor: primaryBlue.withOpacity(0.1), child: const Icon(Icons.person, size: 20, color: primaryBlue)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(claim.employee, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(claim.position, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Text('\$${claim.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF334155))),
                ],
              ),
              const Divider(height: 24, thickness: 0.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(claim.requestDate, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: claim.paymentStatus == 'Paid' ? Colors.green : Colors.red),
                      const SizedBox(width: 6),
                      Text(claim.paymentStatus.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: claim.paymentStatus == 'Paid' ? Colors.green : Colors.red)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PaginationWidget(
        currentPage: _currentPage,
        totalPages: _totalPages,
        onPrev: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
        onNext: _currentPage < _totalPages ? () => setState(() => _currentPage++) : null,
      ),
    );
  }

  void _showClaimDetailDialog(ExpenseClaim claim) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // FIXED: isPending must be inside builder to refresh UI after button click
            final bool isPending = claim.claimStatus == 'Pending';

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Expense Details", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              Text("ID: ${claim.id}", style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          _detailRow(Icons.person_rounded, "Employee Name", claim.employee),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _detailRow(Icons.calendar_today_rounded, "Request", claim.requestDate)),
                              const SizedBox(width: 16),
                              Expanded(child: _detailRow(Icons.event_note_rounded, "Expense", claim.expenseDate)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _detailRow(
                            Icons.info_outline_rounded,
                            "Current Status",
                            claim.claimStatus.toUpperCase(),
                            valueColor: claim.statusColor,
                          ),
                          const SizedBox(height: 16),
                          _detailRow(
                            Icons.payments_rounded,
                            "Total Amount",
                            "\$${claim.amount.toStringAsFixed(2)}",
                            isLargeValue: true,
                          ),
                          const Divider(height: 40),
                          _detailRow(Icons.description_rounded, "Description", claim.description, isMultiline: true),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: isPending
                        ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setDialogState(() => claim.claimStatus = 'Rejected');
                              setState(() {}); // Updates the main list
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text("REJECT", style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setDialogState(() => claim.claimStatus = 'Approved');
                              setState(() {}); // Updates the main list
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text("APPROVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    )
                        : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF334155),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("CLOSE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value, {Color? valueColor, bool isMultiline = false, bool isLargeValue = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: primaryBlue.withOpacity(0.8)),
            const SizedBox(width: 8),
            Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: surfaceColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderLight)),
          child: Text(
            value,
            style: TextStyle(fontSize: isLargeValue ? 18 : 14, fontWeight: isLargeValue ? FontWeight.w900 : FontWeight.w600, color: valueColor ?? const Color(0xFF334155)),
          ),
        ),
      ],
    );
  }
}

class ExpenseClaim {
  final String id, requestDate, expenseDate, employee, position, type, description, vatStatus, paymentStatus;
  String claimStatus;
  final double amount;

  ExpenseClaim({
    required this.id,
    required this.requestDate,
    required this.expenseDate,
    required this.amount,
    required this.employee,
    required this.position,
    required this.type,
    required this.description,
    required this.vatStatus,
    required this.paymentStatus,
    required this.claimStatus,
  });

  // FIXED: Color is now dynamic based on status text
  Color get statusColor {
    switch (claimStatus) {
      case 'Approved': return Colors.green;
      case 'Rejected': return Colors.red;
      default: return Colors.orange;
    }
  }
}