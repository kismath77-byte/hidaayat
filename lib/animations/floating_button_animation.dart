import 'package:flutter/material.dart';

class AnimatedFab extends StatefulWidget {
  final Color backgroundColor;
  final String tooltip;
  final Widget icon;
  final VoidCallback onPressed;

  const AnimatedFab({
    Key? key,
    required this.backgroundColor,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  }) : super(key: key);

  @override
  _AnimatedFabState createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isAnimating =
      false; // Flag to prevent multiple animations on repeated hover

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300), // Duration of one spin
      vsync: this,
    );

    // Define the rotation animation: from 0 to 1 full turn (2 * pi)
    _animation = Tween<double>(
      begin: 0.0,
      end: 2 * 3.14159,
    ).animate(_controller);

    // Listen for animation status changes
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reset(); // Reset to initial state after completing
        _isAnimating = false; // Allow animation again
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleHover(bool isHovering) {
    if (isHovering) {
      if (!_isAnimating) {
        // Only start if not already animating
        _controller.forward(
          from: 0.0,
        ); // Start the animation from the beginning
        _isAnimating = true;
      }
    }
    // No need to do anything on mouse exit if we reset after completion
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleHover(true),
      onExit:
          (_) => _handleHover(
            false,
          ), // Optional: you can remove this if you only want spin on enter
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.rotate(
            angle: _animation.value,
            child: FloatingActionButton.small(
              onPressed: widget.onPressed,
              backgroundColor: widget.backgroundColor,
              tooltip: widget.tooltip,
              child: widget.icon,
            ),
          );
        },
      ),
    );
  }
}
