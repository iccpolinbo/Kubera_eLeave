import 'package:flutter/material.dart';

class ViewLeavePolicyButton extends StatelessWidget {
  final Color? buttonColor;
  final VoidCallback? onPressed;
  final String? text;
  final double? fontSize;
  final EdgeInsets? padding;

  const ViewLeavePolicyButton({
    super.key,
    this.buttonColor = const Color(0xFF29ABE2),
    this.onPressed,
    this.text = 'View Leave Policy',
    this.fontSize = 14.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            padding: padding ?? const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
          child: Text(
            text!,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}