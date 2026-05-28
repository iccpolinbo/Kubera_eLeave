import 'package:flutter/material.dart';
import '../../../body/views/body_screen.dart';
import '../../../home/views/home_screen.dart';

late final Widget child;

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: Center(
        child: const Text(
          'ABOUT US',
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
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white, size: 20),
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
        ),
      ],
      child: const Center(child: Text('About Us Page')),
    );
  }
}