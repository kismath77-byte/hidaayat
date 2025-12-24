import 'package:flutter/material.dart';

class VisionMissionSection extends StatelessWidget {
  const VisionMissionSection({super.key}); // Added named 'key' parameter

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;

        return Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  // Assuming the pattern image is light and subtle
                  // image: DecorationImage(
                  //   image: AssetImage(
                  //     'assets/images/bgh.png', // 👈 REPLACE WITH YOUR PATH
                  //   ),
                  //   repeat: ImageRepeat.repeat,
                  //   scale: 0.5, // Adjust scale if needed
                  // ),
                  color: Colors.white, // Base color
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "Our Guiding Principles",
                    style: TextStyle(
                      fontSize: isMobile ? 24 : 36,
                      fontWeight: FontWeight.bold,
                      color:
                          Colors.teal.shade700, // A vibrant color for emphasis
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),

                  // Vision Section
                  Container(
                    width: double.infinity,
                    // width:
                    //     isMobile
                    //         ? double.infinity
                    //         : constraints.maxWidth *
                    //             0.7, // Constrain width on larger screens
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(
                        189,
                        224,
                        242,
                        241,
                      ), // Light background for contrast
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.visibility_outlined, // Vision icon
                          size: isMobile ? 40 : 50,
                          color: Colors.teal.shade600,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Our Vision",
                          style: TextStyle(
                            fontSize: isMobile ? 20 : 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "To be the leading destination for meaningful and faith-inspired gifts that nurture the soul, strengthen bonds, and celebrate traditions across the world.",
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            height: 1.5,
                            color: Colors.grey.shade700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Mission Section
                  Container(
                    width: double.infinity,
                    // width:
                    //     isMobile
                    //         ? double.infinity
                    //         : constraints.maxWidth *
                    //             0.7, // Constrain width on larger screens
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(
                        189,
                        224,
                        242,
                        241,
                      ), // // Light background for contrast
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_outlined, // Mission icon
                          size: isMobile ? 40 : 50,
                          color: Colors.teal.shade600,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Our Mission",
                          style: TextStyle(
                            fontSize: isMobile ? 20 : 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Our mission is to provide thoughtfully curated, high-quality gifts with sincere service, inspiring our buyers while dedicating a portion of our income to support masjid maintenance and various global charity efforts — bringing double the reward for those who give.",
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            height: 1.5,
                            color: Colors.grey.shade700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
