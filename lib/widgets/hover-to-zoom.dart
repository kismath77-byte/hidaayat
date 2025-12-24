import 'package:flutter/material.dart';

class HoverToZoom extends StatefulWidget {
  final ImageProvider image;
  final double zoomFactor;

  HoverToZoom({required this.image, this.zoomFactor = 1.5});

  @override
  _HoverToZoomState createState() => _HoverToZoomState();
}

class _HoverToZoomState extends State<HoverToZoom> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (event) => setState(() => _isHovering = true),
      onExit: (event) => setState(() => _isHovering = false),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image(image: widget.image),
          if (_isHovering)
            Transform.scale(
              scale: widget.zoomFactor,
              child: Image(image: widget.image),
            ),
        ],
      ),
    );
  }
}
