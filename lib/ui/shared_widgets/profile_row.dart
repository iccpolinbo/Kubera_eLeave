import 'package:flutter/material.dart';

class ProfileRow extends StatelessWidget {
  final String userName;
  final String position;
  final Color blueColor;

  const ProfileRow({
    super.key,
    this.userName = 'User Name',
    this.position = 'Position',
    this.blueColor = const Color(0xFF29ABE2),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(        // ✅ remove const
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(             // ✅ add this
              color: Colors.black,
              width: 0.2,
            ),
          ),
          child: Icon(Icons.person, color: blueColor, size: 36),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              userName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              position,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ],
    );
  }
}