import 'package:flutter/material.dart';

class HoverableText extends StatefulWidget {
  final String text;
  final VoidCallback onTap;

  const HoverableText({required this.text, required this.onTap});

  @override
  _HoverableTextState createState() => _HoverableTextState();
}

class _HoverableTextState extends State<HoverableText> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Text(
          widget.text,
          style: TextStyle(
            fontSize: 10,
            fontWeight: _isHovered ? FontWeight.bold : FontWeight.normal,
            fontStyle: _isHovered ? FontStyle.italic : FontStyle.normal,
            color: _isHovered ? Colors.teal.shade600 : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
