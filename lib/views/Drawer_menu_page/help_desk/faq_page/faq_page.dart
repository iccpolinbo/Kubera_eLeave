import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';
import '../../../body_page/body_page.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});
  Widget build(BuildContext context) {
    return BodyPage(
    title: Center(
      child:  Text(
        'FAQ',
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
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_)
        =>HomePage())),
      ),
    ],
    child: const Center(child: Text('FAQ')),
  );
  }
}

