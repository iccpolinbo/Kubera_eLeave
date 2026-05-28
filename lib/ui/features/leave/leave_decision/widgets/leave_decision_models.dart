class LeaveDecisionRecord {
  final String id, requester, department, requestDate, leavePeriod, leaveType, reason, remarks, approver;
  String status;

  LeaveDecisionRecord({
    required this.id,
    required this.requester,
    required this.department,
    required this.requestDate,
    required this.leavePeriod,
    required this.leaveType,
    required this.reason,
    required this.remarks,
    required this.status,
    required this.approver,
  });

  // Factory method to create from API response
  factory LeaveDecisionRecord.fromJson(Map<String, dynamic> json, Map<String, String> empDeptMap) {
    final requesterName = json['empName'] ?? json['userName'] ?? json['requester'] ?? 'Unknown';
    final department = empDeptMap[requesterName] ?? json['department'] ?? json['deptName'] ?? 'N/A';

    return LeaveDecisionRecord(
      id: json['id'] ?? json['leaveId'] ?? json['requestId'] ?? 'N/A',
      requester: requesterName,
      department: department,
      requestDate: _formatDate(json['requestDate']),
      leavePeriod: _formatLeavePeriod(json['startDate'], json['endDate']),
      leaveType: json['leaveType'] ?? json['timeOffType'] ?? 'N/A',
      reason: json['reason'] ?? json['reasonCode'] ?? 'N/A',
      remarks: json['remarks'] ?? json['comments'] ?? '',
      status: json['status'] ?? json['appStatus'] ?? 'Pending',
      approver: json['approver'] ?? json['approverName'] ?? 'Pending',
    );
  }

  static String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dt = DateTime.parse(date.toString());
      return '${dt.day} ${_getMonthAbbr(dt.month)} ${dt.year}';
    } catch (e) {
      return date.toString();
    }
  }

  static String _formatLeavePeriod(dynamic start, dynamic end) {
    if (start == null) return 'N/A';
    final startStr = _formatDate(start);
    if (end == null || start == end) return startStr;
    final endStr = _formatDate(end);
    return '$startStr – $endStr';
  }

  static String _getMonthAbbr(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}