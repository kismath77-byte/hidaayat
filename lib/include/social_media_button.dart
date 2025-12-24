// lib/widgets/social_media_hover_fab.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../animations/floating_button_animation.dart'; // Adjust path if needed

class SocialMediaHoverFab extends StatefulWidget {
  final Color backgroundColor;
  final String tooltip;
  final Widget icon;

  const SocialMediaHoverFab({
    super.key,
    required this.backgroundColor,
    required this.tooltip,
    required this.icon,
  });

  @override
  State<SocialMediaHoverFab> createState() => _SocialMediaHoverFabState();
}

class _SocialMediaHoverFabState extends State<SocialMediaHoverFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation; // For opacity
  late Animation<Offset> _slideAnimation; // For sliding effect

  bool _isExpanded = false; // Renamed from _isHovering for clarity on mobile

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250), // Fast animation
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(
        0.5,
        0.0,
      ), // Start from the right side of its final position
      end: Offset.zero, // End at its normal position
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Original hover functions (will still work for desktop/web)
  void _onEnter(PointerEvent details) {
    if (!_isExpanded) {
      setState(() {
        _isExpanded = true;
      });
      _animationController.forward();
    }
  }

  void _onExit(PointerEvent details) {
    if (_isExpanded) {
      setState(() {
        _isExpanded = false;
      });
      _animationController.reverse();
    }
  }

  // New function for tap interaction
  void _onTapMainButton() {
    setState(() {
      _isExpanded = !_isExpanded; // Toggle the expanded state
    });

    if (_isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    print("LABLE ::: $label");
    return SizedBox(
      width: 40, // Match typical small FAB size
      height: 40,
      child: FloatingActionButton.small(
        heroTag: label, // IMPORTANT: Each FAB needs a unique heroTag
        onPressed: () {
          // Hide buttons after selection, regardless of tap or hover
          setState(() {
            _isExpanded = false;
          });
          _animationController.reverse();
          onPressed(); // Perform the social media action
        },
        backgroundColor: color.withAlpha(
          200,
        ), // Slightly transparent background
        tooltip: label,
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  // Helper function to launch URLs
  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not launch $url')));
      print('Could not launch $url'); // For debugging
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // GestureDetector to handle taps on mobile
      onTap: _onTapMainButton, // Tapping anywhere in the GestureDetector area
      child: MouseRegion(
        // MouseRegion for hover effects on desktop/web
        onEnter: _onEnter,
        onExit: _onExit,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Animated social media buttons
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                if (_animationController.value == 0 && !_isExpanded) {
                  return const SizedBox.shrink();
                }

                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // --- NEW: TikTok Button ---
                        _buildSocialButton(
                          icon: FontAwesomeIcons.tiktok,
                          label: 'TikTok',
                          color:
                              Colors
                                  .black, // TikTok's primary color is often black or a vibrant pink
                          onPressed:
                              () => _launchURL(
                                'https://www.tiktok.com/@user50295967075823?lang=en',
                              ), // Replace with actual URL
                        ),
                        const SizedBox(width: 5),

                        // --- NEW: Twitter Button ---
                        _buildSocialButton(
                          icon: FontAwesomeIcons.xTwitter,
                          label: 'Twitter',
                          color: Colors.black, // Twitter's brand blue
                          onPressed:
                              () => _launchURL(
                                'https://x.com/Hidaayat_com',
                              ), // Replace with actual URL (X.com for Twitter)
                        ),
                        const SizedBox(width: 5),

                        // Existing YouTube Button
                        _buildSocialButton(
                          icon: FontAwesomeIcons.youtube,
                          label: 'YouTube',
                          color: Colors.red.shade600,
                          onPressed:
                              () => _launchURL(
                                'https://www.youtube.com/@Hidaayat_com',
                              ), // Replace with actual URL
                        ),
                        const SizedBox(width: 5),

                        // Existing Instagram Button
                        _buildSocialButton(
                          icon: FontAwesomeIcons.instagram,
                          label: 'Instagram',
                          color: Colors.pink.shade600,
                          onPressed:
                              () => _launchURL(
                                'https://www.instagram.com/hidaayat_official/',
                              ), // Replace with actual URL
                        ),
                        const SizedBox(width: 5),

                        // Existing Facebook Button
                        _buildSocialButton(
                          icon: FontAwesomeIcons.facebook,
                          label: 'Facebook',
                          color: Colors.blue.shade800,
                          onPressed:
                              () => _launchURL(
                                'https://web.facebook.com/profile.php?id=61577611982994',
                              ), // Replace with actual URL
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            // Spacer between the animated child buttons and the main FAB
            SizedBox(width: _isExpanded ? 5 : 0),

            // The main "Link Social Media" FAB
            AnimatedFab(
              backgroundColor: widget.backgroundColor,
              tooltip: widget.tooltip,
              icon: widget.icon,
              onPressed:
                  _onTapMainButton, // Use the same tap handler for the main button
            ),
          ],
        ),
      ),
    );
  }
}
