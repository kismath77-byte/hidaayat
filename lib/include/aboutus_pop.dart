import 'package:flutter/material.dart';

class AboutUsSection extends StatelessWidget {
  // Named 'key' parameter added as per best practice
  const AboutUsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine if the device is mobile based on screen width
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
                crossAxisAlignment:
                    CrossAxisAlignment.center, // Center content horizontally
                children: [
                  Text(
                    "Our Journey",
                    style: TextStyle(
                      fontSize: isMobile ? 24 : 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade700, // A warm color
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Flex(
                    direction: isMobile ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Left Section (Text Content)
                      Expanded(
                        flex:
                            isMobile
                                ? 0
                                : 3, // Give more flex to text on larger screens
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Founded just a year ago in Saudi Arabia, our e-commerce platform was born from a simple yet powerful idea: to offer meaningful, faith-inspired gifts that connect hearts and honor traditions. Starting with carefully curated products like the Holy Quran, premium dates, and pure water, we set out to bring blessings and joy to every gift-giving moment.",
                                style: TextStyle(
                                  fontSize: isMobile ? 14 : 14,
                                  height: 1.5,
                                  color: Colors.grey.shade800,
                                ),
                                textAlign:
                                    isMobile
                                        ? TextAlign.center
                                        : TextAlign.justify,
                              ),
                              const SizedBox(height: 15),
                              Text(
                                "Today, we are proud to have expanded beyond Saudi Arabia, launching in Sri Lanka and reaching customers around the world. Our vision is to become a global destination for thoughtful gifts that nourish the soul and celebrate cultural heritage.",
                                style: TextStyle(
                                  fontSize: isMobile ? 14 : 14,
                                  height: 1.5,
                                  color: Colors.grey.shade800,
                                ),
                                textAlign:
                                    isMobile
                                        ? TextAlign.center
                                        : TextAlign.justify,
                              ),
                              const SizedBox(height: 15),
                              Text(
                                "At the core of our business is a commitment to quality, authenticity, and heartfelt service. We believe that every gift carries a story and a blessing, and we strive to make each experience special for both the giver and the receiver.",
                                style: TextStyle(
                                  fontSize: isMobile ? 14 : 14,
                                  height: 1.5,
                                  color: Colors.grey.shade800,
                                ),
                                textAlign:
                                    isMobile
                                        ? TextAlign.center
                                        : TextAlign.justify,
                              ),
                              const SizedBox(height: 15),
                              Text(
                                "As we grow internationally, we remain dedicated to our mission: to inspire and enrich lives through gifts that embody love, faith, and tradition. Join us on this journey of spreading kindness and meaningful connections across the globe.",
                                style: TextStyle(
                                  fontSize: isMobile ? 14 : 14,
                                  height: 1.5,
                                  color: Colors.grey.shade800,
                                ),
                                textAlign:
                                    isMobile
                                        ? TextAlign.center
                                        : TextAlign.justify,
                              ),
                              // const SizedBox(height: 20),
                              // Center(
                              //   // Center the button on mobile
                              //   child: ElevatedButton(
                              //     onPressed: () {
                              //       // Implement navigation to a "Learn More" or "Contact Us" page
                              //       print("Learn More About Us button pressed!");
                              //     },
                              //     style: ElevatedButton.styleFrom(
                              //       backgroundColor:
                              //           Colors.teal.shade600, // Matching the theme
                              //       foregroundColor: Colors.white,
                              //       padding: EdgeInsets.symmetric(
                              //         horizontal: isMobile ? 30 : 40,
                              //         vertical: isMobile ? 12 : 16,
                              //       ),
                              //       textStyle: TextStyle(
                              //         fontSize: isMobile ? 14 : 16,
                              //         fontWeight: FontWeight.bold,
                              //       ),
                              //       shape: RoundedRectangleBorder(
                              //         borderRadius: BorderRadius.circular(8.0),
                              //       ),
                              //     ),
                              //     child: const Text("Learn More"),
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ),

                      // Right Section (Image/Visual Element)
                      if (!isMobile) // Only show image on larger screens for better layout
                        Expanded(
                          flex: 2, // Less flex for image than text
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset("assets/images/aboutus.jpeg"),
                              // child: Image.network(
                              //   'https://via.placeholder.com/400x600/F0E6D8/8B4513?text=About+Us+Image', // Placeholder image, replace with your actual image
                              //   fit: BoxFit.cover,
                              //   width: double.infinity,
                              //   height: 400, // Fixed height for desktop
                              // ),
                            ),
                          ),
                        ),
                    ],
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
