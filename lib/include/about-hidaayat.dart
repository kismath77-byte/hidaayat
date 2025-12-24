import 'package:flutter/material.dart';

class AboutHaramainSection extends StatelessWidget {
  final GlobalKey _secKeyAboutus;
  const AboutHaramainSection(this._secKeyAboutus);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      key: _secKeyAboutus,
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Left Text Section
                  Expanded(
                    flex: isMobile ? 0 : 1,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // --- START OF UPDATED TEXT SECTION ---
                          _buildParagraph(
                            "Founded just a year ago in Saudi Arabia, our e-commerce platform was born from a simple yet powerful idea: to offer meaningful, faith-inspired gifts that connect hearts and honor traditions. Starting with carefully curated products like the Holy Quran, premium dates, pure water & many more substances to be added in the future, we set out to bring blessings and joy to every gift-giving moment.",
                            isMobile,
                          ),
                          const SizedBox(height: 15),
                          _buildParagraph(
                            "Today, we are proud to have expanded beyond Saudi Arabia, launching globally and reaching customers around the world. Our vision is to become a global destination for thoughtful gifts that nourish the soul and celebrate cultural heritage.",
                            isMobile,
                          ),
                          const SizedBox(height: 15),
                          _buildParagraph(
                            "At the core of our business is a commitment to quality, authenticity, and heartfelt service. We believe that every gift carries a story and a blessing, and we strive to make each experience special for both the giver and the receiver.",
                            isMobile,
                          ),
                          const SizedBox(height: 15),
                          _buildParagraph(
                            "As we grow internationally, we remain dedicated to our mission: to inspire and enrich lives through gifts that embody love, faith, and tradition. Join us on this journey of spreading kindness and meaningful connections across the globe.",
                            isMobile,
                          ),
                          // --- END OF UPDATED TEXT SECTION ---
                        ],
                      ),
                    ),
                  ),

                  // Right Image Section
                  Visibility(
                    visible: isMobile ? false : true,
                    child: Expanded(
                      flex: isMobile ? 0 : 1,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/images/aboutus.png', // Replace with your image URL
                            fit: BoxFit.cover,
                            height: isMobile ? 200 : 400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // FAQ Section
              const SizedBox(height: 20),
              const FAQSection(),
            ],
          ),
        );
      },
    );
  }
}

// Helper method for consistent text styling (added to the class)
Widget _buildParagraph(String text, bool isMobile) {
  return Text(
    text,
    style: TextStyle(
      fontSize: isMobile ? 16 : 14,
      height: 1.5,
      color: Colors.grey.shade800,
    ),
    // Use justify alignment for a block of text, or start for less formal/cleaner alignment
    textAlign: TextAlign.justify,
  );
}

// The FAQSection class remains unchanged and is omitted for brevity.
// You must ensure you include the full FAQSection class in your final file.
// ... (The rest of the code for FAQSection is below for completion) ...

class FAQSection extends StatelessWidget {
  const FAQSection({super.key});

  final List<Map<String, String>> faqItems = const [
    {
      "question": "1. What services does Hidaayat.com Gifts offer?",
      "answer":
          "We offer a variety of distribution packages tailored for pilgrims in Makkah, the Makkah Region, and the Madinah Region.",
    },
    {
      "question": "2. How can I choose the right package for distribution?",
      "answer":
          "Our website provides detailed information about each package to help you make the right choice.",
    },
    {
      "question": "3. How is the distribution carried out?",
      "answer":
          "Distributions are managed by our trusted agents and partners in Saudi Arabia. The service providers' details are mentioned in the Partner link.",
    },
    {
      "question": "4. Will I receive updates about the gift distribution?",
      "answer":
          "Yes. You will receive a first message confirming your order, and a second message once the gifts have been successfully distributed to the pilgrims.",
    },
    {
      "question": "5. Can I place a custom order for distribution?",
      "answer":
          "Yes, custom orders are available. Please contact us for more details on support@hidaayat.com or on our WhatsApp link on the page.",
    },
    {
      "question": "6. What payment methods do you accept?",
      "answer":
          "We accept major credit cards, PayPal, and direct bank transfers.",
    },
    {
      "question": "7. How can I contact Hidaayat.com for further inquiries?",
      "answer":
          "You can reach us through our Contact page or by emailing our support team (support@hidaayat.com)",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          faqItems.map((faq) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.teal.shade200, Colors.teal.shade300],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(
                        0.05,
                      ), // Fixed opacity issue
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: ExpansionTile(
                    // --- ADD THESE LINES TO REMOVE THE BORDER ---
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(
                        color: Colors.transparent,
                      ), // Border when expanded
                    ),
                    collapsedShape: const RoundedRectangleBorder(
                      side: BorderSide(
                        color: Colors.transparent,
                      ), // Border when collapsed
                    ),

                    // --- END OF NEW LINES ---
                    tilePadding: const EdgeInsets.symmetric(horizontal: 8),
                    expandedAlignment: Alignment.topLeft,
                    backgroundColor: Colors.transparent,
                    collapsedBackgroundColor: Colors.transparent,

                    title: Text(
                      faq["question"]!,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: Colors.teal.shade800,
                      ),
                    ),
                    collapsedIconColor: Colors.teal.shade700,
                    iconColor: Colors.teal.shade900,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15.0,
                          vertical: 4,
                        ),
                        child: Text(
                          faq["answer"]!,
                          style: TextStyle(
                            fontSize: 14,
                            color: const Color.fromARGB(255, 0, 37, 31),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }
}
