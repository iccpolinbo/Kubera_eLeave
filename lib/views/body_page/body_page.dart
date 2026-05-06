import 'package:flutter/material.dart';

class BodyPage extends StatelessWidget {
  const BodyPage({
    Key? key,
    required this.child,
    this.leading,
    this.title,
    this.actions,
    this.bottomNavigationBar,
  }) : super(key: key);

  final Widget child;
  final Widget? leading;
  final Widget? title;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;

  static const Color primaryBlue = Color(0xFF29ABE2);
  static const Color cardGray = Color(0xFFEFEFF4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBlue,
      bottomNavigationBar: bottomNavigationBar,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: leading,
        title: title,
        actions: actions,
      ),
      body: SafeArea(
        top: true,
        bottom: false,
        child: Container(
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}