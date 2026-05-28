import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../../data/services/auth_service.dart';
import '../../../body/views/body_screen.dart';
import '../../../home/views/home_screen.dart';


class LeavePolicyPage extends StatefulWidget {
  const LeavePolicyPage({super.key});

  @override
  State<LeavePolicyPage> createState() => _LeavePolicyPageState();
}

class _LeavePolicyPageState extends State<LeavePolicyPage> {
  static const String _baseUrl = 'https://www.icckh.com/app/dev/icc/eleave';

  bool _isLoading = true;
  String? _error;

  List<Map<String, dynamic>> _allPolicies = [];
  Map<String, dynamic>? _mainPolicy;

  @override
  void initState() {
    super.initState();
    _fetchPolicies();
  }

  Future<void> _fetchPolicies() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final token = await AuthService.getToken();
      final headers = {
        'Authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      };

      final response = await http.get(
        Uri.parse('$_baseUrl/api/Policy/GetAllPolicy'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Policy response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        List<dynamic> policies = [];
        if (decoded is List) {
          policies = decoded;
        } else if (decoded is Map) {
          policies = decoded['data'] ?? decoded['Data'] ?? decoded['result'] ?? decoded['items'] ?? [];
        }

        debugPrint('✅ Found ${policies.length} policies');

        final List<Map<String, dynamic>> convertedPolicies = [];
        for (var item in policies) {
          if (item is Map<String, dynamic>) {
            convertedPolicies.add(item);
          } else if (item is Map) {
            convertedPolicies.add(Map<String, dynamic>.from(item));
          }
        }

        _allPolicies = convertedPolicies;

        if (_allPolicies.isNotEmpty) {
          _mainPolicy = _allPolicies.firstWhere(
                (p) => p['id'] == 1 || (p['policy']?.toString().contains('<div>') ?? false),
            orElse: () => _allPolicies.first,
          );
        }

        setState(() => _isLoading = false);
      } else {
        throw Exception('Failed to load policies: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ _fetchPolicies error: $e');
      setState(() {
        _error = 'Failed to load policy data. Please try again.';
        _isLoading = false;
      });
    }
  }

  String _getPolicyDate() {
    if (_mainPolicy != null && _mainPolicy!['createDate'] != null) {
      try {
        final date = DateTime.parse(_mainPolicy!['createDate'].toString());
        const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        return '${date.day}-${months[date.month - 1]}-${date.year}';
      } catch (e) {
        return '01-Jan-2025';
      }
    }
    return '01-Jan-2025';
  }

  List<Map<String, dynamic>> get _otherPolicies =>
      _allPolicies.where((p) => p['id'] != 1).toList();

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: const Center(
        child: Text(
          'LEAVE POLICY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white),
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null && _allPolicies.isEmpty
                ? _buildErrorState()
                : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.green.shade200,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.green.shade800,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF43A047).withAlpha(76),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.policy_outlined, color: Colors.white, size: 36),
                        const SizedBox(height: 8),
                        const Text(
                          "Regulation",
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Date: ${_getPolicyDate()} (Version 1)",
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withAlpha(217),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // GENERAL RULES SECTION
                  if (_mainPolicy != null && _mainPolicy!['policy'] != null)
                    _buildSectionFromHtml(
                      title: "General Rules",
                      icon: Icons.rule_outlined,
                      color: const Color(0xFF1A73E8),
                      htmlContent: _mainPolicy!['policy'].toString(),
                    ),

                  if (_mainPolicy != null) const SizedBox(height: 12),

                  // OTHER POLICIES SECTION
                  if (_otherPolicies.isNotEmpty)
                    _buildOtherPoliciesSection(),

                  const SizedBox(height: 12),

                  // FOOTER NOTE
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: Colors.amber.shade700, size: 18),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            "This policy will be visible to all employees.",
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: Color(0xFF1A1A2E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionFromHtml({
    required String title,
    required IconData icon,
    required Color color,
    required String htmlContent,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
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
              color: color.withAlpha(20),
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
            child: _parseHtmlContent(htmlContent),
          ),
        ],
      ),
    );
  }

  Widget _buildOtherPoliciesSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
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
              color: const Color(0xFFE53935).withAlpha(20),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.gavel_outlined, color: Color(0xFFE53935), size: 18),
                SizedBox(width: 8),
                Text(
                  "Additional Policies",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE53935),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: _otherPolicies.map(_buildAdditionalPolicy).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalPolicy(Map<String, dynamic> policy) {
    final policyText = policy['policy']?.toString() ?? '';
    final createBy = policy['createBy']?.toString() ?? 'Admin';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8).withAlpha(26),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              policy['id'].toString(),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A73E8),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  policyText,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Created by: $createBy",
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _parseHtmlContent(String htmlContent) {
    String cleanHtml = htmlContent
        .replaceAll('<div>', '\n')
        .replaceAll('</div>', '')
        .replaceAll('<b>', '')
        .replaceAll('</b>', '')
        .replaceAll('<span>', '')
        .replaceAll('</span>', '')
        .replaceAll('<u>', '')
        .replaceAll('</u>', '')
        .replaceAll('<br>', '\n')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'<span[^>]*>'), '')
        .replaceAll(RegExp(r'<div[^>]*>'), '\n')
        .replaceAll(RegExp(r'style="[^"]*"'), '')
        .replaceAll(RegExp(r'font-weight:[^;]*;?'), '')
        .replaceAll(RegExp(r'text-decoration:[^;]*;?'), '')
        .replaceAll(RegExp(r'color:[^;]*;?'), '');

    List<String> lines = cleanHtml.split('\n');
    List<Widget> widgets = [];

    for (String line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      final numberMatch = RegExp(r'^(\d+)\.').firstMatch(line);
      if (numberMatch != null) {
        String number = numberMatch.group(1)!;
        String content = line.substring(line.indexOf('.') + 1).trim();
        widgets.add(_buildPolicyRule(number, content));
      } else if (line.toLowerCase().contains('approval flow') ||
          line.toLowerCase().contains('al approval flow')) {
        widgets.add(const SizedBox(height: 8));
        widgets.add(_buildApprovalFlowTitle(line));
      } else if (line.startsWith('*')) {
        String content = line.substring(1).trim();
        widgets.add(_buildApprovalFlowItem(content));
      } else if (line.isNotEmpty) {
        widgets.add(_buildRegularText(line));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildPolicyRule(String number, String text) {
    bool hasRedText = text.toLowerCase().contains('cut al') ||
        text.toLowerCase().contains('penalty') ||
        text.toLowerCase().contains('last warning') ||
        text.toLowerCase().contains('apply both') ||
        text.toLowerCase().contains('3days');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF1A73E8).withAlpha(26),
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A73E8),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: hasRedText
                ? _buildRichText(text)
                : Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: Color(0xFF1A1A2E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRichText(String text) {
    List<TextSpan> spans = [];
    String remaining = text;

    final patterns = [
      r'cut AL\*?3?',
      r'cut AL',
      r'penalty \d+\$',
      r'last warning or fire',
      r'Apply both at office or at customer side',
      r'3days',
    ];

    while (remaining.isNotEmpty) {
      int earliestIndex = remaining.length;
      String? matchedPattern;

      for (String pattern in patterns) {
        final regex = RegExp(pattern, caseSensitive: false);
        final match = regex.firstMatch(remaining);
        if (match != null && match.start < earliestIndex) {
          earliestIndex = match.start;
          matchedPattern = match.group(0);
        }
      }

      if (earliestIndex < remaining.length && matchedPattern != null) {
        if (earliestIndex > 0) {
          spans.add(TextSpan(
            text: remaining.substring(0, earliestIndex),
            style: const TextStyle(color: Color(0xFF1A1A2E)),
          ));
        }
        spans.add(TextSpan(
          text: matchedPattern,
          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ));
        remaining = remaining.substring(earliestIndex + matchedPattern.length);
      } else {
        spans.add(TextSpan(
          text: remaining,
          style: const TextStyle(color: Color(0xFF1A1A2E)),
        ));
        break;
      }
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 13.5, height: 1.5),
        children: spans,
      ),
    );
  }

  Widget _buildApprovalFlowTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF8E24AA),
        ),
      ),
    );
  }

  Widget _buildApprovalFlowItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 13.5, color: Color(0xFF8E24AA))),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF1A1A2E)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegularText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFF1A1A2E)),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            _error ?? 'Failed to load policy data',
            style: const TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchPolicies,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A73E8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}