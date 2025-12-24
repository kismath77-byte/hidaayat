import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../js/js-interop.dart';
import '../widgets/gift-desc-all.dart';
import '../widgets/hoverable-text.dart';

class DonationStats extends StatelessWidget {
  const DonationStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      color: Colors.black,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Donation Impact',
            style: GoogleFonts.poppins(
              color: Colors.tealAccent,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 40,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: const [
              AnimatedStat(
                end: 12340,
                label: 'Gifts Delivered',
                durationSeconds: 3,
              ),
              AnimatedStat(
                end: 65,
                label: 'Countries Participated',
                durationSeconds: 2,
              ),
              AnimatedStat(
                end: 728,
                label: 'Active Donors',
                durationSeconds: 2,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AnimatedStat extends StatefulWidget {
  final int end;
  final String label;
  final int durationSeconds;

  const AnimatedStat({
    super.key,
    required this.end,
    required this.label,
    this.durationSeconds = 2,
  });

  @override
  State<AnimatedStat> createState() => _AnimatedStatState();
}

class _AnimatedStatState extends State<AnimatedStat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<int> _animation;
  bool _hasAnimated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.durationSeconds),
    );
    _animation = IntTween(begin: 0, end: widget.end).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startAnimation() {
    if (!_hasAnimated) {
      _controller.forward();
      _hasAnimated = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.label),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.3) {
          _startAnimation();
        }
      },
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder:
                (context, child) => Text(
                  NumberFormat.decimalPattern().format(_animation.value),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.label,
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class AboutHidaayat extends StatelessWidget {
  const AboutHidaayat({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      color: Colors.grey[900],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About Hidaayat',
            style: GoogleFonts.poppins(
              color: Colors.cyanAccent,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'We started Hidaayat to spread love and support for those embarking on a sacred journey. By delivering meaningful gifts in Makkah and Madina, we connect hearts across the globe.',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {},
            child: Text(
              'Read more →',
              style: GoogleFonts.poppins(color: Colors.cyanAccent),
            ),
          ),
        ],
      ),
    );
  }
}

class CallToActionSection extends StatelessWidget {
  final Map<String, dynamic> product;
  const CallToActionSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.tealAccent, Colors.teal.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Ready to give the gift of barakah?',
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.tealAccent,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              _showGiftDialog(
                context,
                product,
                // widget.product['title'].toString(),
                // widget.product['proimg'].toString(),
              );
            },
            child: Text(
              'Start Gifting Now',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _showGiftDialog(
    BuildContext context,
    Map<String, dynamic> product,
  ) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "GiftDialog",
      transitionDuration: Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 600, // 👈 Limit width
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: Material(
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ProductDescription(
                product: product,
                // imgpath: product['proimg'].toString(),
                // title: product['title'].toString(),
              ), // 👈 Your custom widget
            ),
            // child: Scaffold(
            //   backgroundColor: Colors.white,
            //   body: ProductDescription(),
            // ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(fontSize: 12, color: Colors.grey.shade700);

    return Stack(
      children: [
        Container(
          width: double.infinity,
          color: Colors.black,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Wrap(
                spacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  _footerLink('About', ''),
                  _footerLink('Contact', ''),
                  // _footerLink('Privacy Policy', ''),
                  // _footerLink('Privacy Policy', ''),
                  // _footerLink('Instagram', ''),
                  // _footerLink('Facebook', ''),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 300,
                child: TextField(
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    hintText: 'Enter your email to stay updated',
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[900],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      iconSize: 20,
                      icon: const Icon(Icons.send, color: Colors.tealAccent),
                      onPressed: () {},
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Text(
              //   'Developed and maintained by ',
              //   style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
              // ),
              Container(
                // color: Colors.grey.shade200,
                padding: EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Developed and maintained by ',
                      style: textStyle.copyWith(fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: HoverableText(
                        onTap: () {
                          // _launchURL('https://your-link.com');
                          openInNewTab('https://ecodesys.net');
                        },
                        text: ' Ecode Systems.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Positioned(
        //   bottom: 80,
        //   right: 16,
        //   child: FloatingActionButton(
        //     onPressed: () {},
        //     backgroundColor: Colors.green,
        //     child: const Icon(FontAwesomeIcons.whatsapp),
        //   ),
        // ),

        // Positioned(
        //   bottom: 150,
        //   right: 16,
        //   child: FloatingActionButton(
        //     onPressed: () {},
        //     backgroundColor: Colors.deepPurple,
        //     tooltip: 'Change Language',
        //     child: const Icon(Icons.language),
        //   ),
        // ),
        // Positioned(
        //   bottom: 16,
        //   right: 16,
        //   child: FloatingActionButton.extended(
        //     onPressed: () {},
        //     backgroundColor: Colors.cyanAccent,
        //     label: const Text('Cart'),
        //     icon: const Icon(Icons.shopping_cart),
        //   ),
        // ),
      ],
    );
  }

  Widget _footerLink(String text, String url) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: HoverableText(
        onTap: () {
          // Open Terms and Conditions
          //print('Terms and Conditions clicked');
          openInNewTab(url);
        },
        text: text,
      ),
    );
    // return TextButton(
    //   onPressed: () {},
    //   child: Text(text, style: GoogleFonts.poppins(color: Colors.cyanAccent)),
    // );
  }
}
