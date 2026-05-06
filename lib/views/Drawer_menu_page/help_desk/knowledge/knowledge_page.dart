import 'package:flutter/material.dart';
import 'package:kubera_eleave/views/home_page/home_page.dart';

import '../../../body_page/body_page.dart';

late final Widget child;

class KnowledgePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BodyPage(
      title: Center(
        child:  Text(
          'KNOWLEDGE',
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
          onPressed: () => Navigator.pop(context),
        ),
      ],
      child: const Center(child: Text('Knowledge')),
    );
  }
}