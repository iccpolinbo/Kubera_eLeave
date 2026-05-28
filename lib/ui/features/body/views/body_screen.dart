import 'package:flutter/material.dart';

Route<T> instantRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, __, ___) => page,
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
);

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

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: true,
      extendBodyBehindAppBar: false,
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
      body: Stack(
        children: [
          // Layer 1: Blue top (AppBar continuation)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 40,
            child: Container(color: primaryBlue),
          ),
          // Layer 2: White fills EVERYTHING below — full screen size, never shrinks
          Positioned(
            top: 0,
            left: 0,
            width: screenWidth,
            height: screenHeight, // ✅ Hard pixel value — keyboard cannot affect this
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
            ),
          ),
          // Layer 3: Content sits on top
          SafeArea(
            top: true,
            bottom: false,
            child: SizedBox(
              width: screenWidth,
              height: screenHeight,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}