import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SmartFoodsPartnerWidget extends StatelessWidget {
  const SmartFoodsPartnerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Define breakpoint for mobile layout
    final isMobile = screenWidth < 600; // <--- The definition for isMobile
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
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Text(
                "Our Gift's Resource Partner in Saudi Arabia",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal.shade700,
                ),
              ),
            ),
            if (isMobile)
              // Stack cards vertically on mobile devices
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment:
                    CrossAxisAlignment.stretch, // Stretch cards to full width
                children: [
                  _buildPartnerCard(context),
                  _buildPartnerCardSaudi(context),
                ],
              )
            else
              // Place cards side-by-side on larger screens
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildPartnerCard(context)),
                  Expanded(child: _buildPartnerCardSaudi(context)),
                ],
              ),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.start,
            //   crossAxisAlignment: CrossAxisAlignment.start,
            //   children: [
            //     SizedBox(
            //       width: (MediaQuery.of(context).size.width / 2) - 20,
            //       child: _buildPartnerCard(context),
            //     ),
            //     SizedBox(
            //       width: (MediaQuery.of(context).size.width / 2) - 20,
            //       child: _buildPartnerCardSaudi(context),
            //     ),
            //   ],
            // ),
          ],
        ),
      ],
    );
  }

  Widget _buildPartnerCardSaudi(BuildContext context) {
    // Determine if it's a smaller screen to adjust layout
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Card(
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
        side: BorderSide(color: Colors.green.shade700, width: 2.0),
      ),
      color: const Color.fromARGB(150, 255, 255, 255),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Image.asset(
              'assets/images/saudico.png', // Replace with your Smart Foods logo asset path
              height: 140,
            ),
            const SizedBox(height: 15),

            const Divider(height: 30, thickness: 1),

            AboutSaudiCompany(),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerCard(BuildContext context) {
    // Determine if it's a smaller screen to adjust layout
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Card(
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
        side: BorderSide(color: Colors.green.shade700, width: 2.0),
      ),
      color: const Color.fromARGB(150, 255, 255, 255),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Image.asset(
              'assets/images/smart-food-logo.png', // Replace with your Smart Foods logo asset path
              height: 80,
            ),
            const SizedBox(height: 15),
            Text(
              'مؤسسة الأغذية الذكية للتجارة',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Smart Foods Trading Est.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
              ),
            ),
            const Divider(height: 30, thickness: 1),
            if (isSmallScreen) ...[
              _buildContactInfoSmallScreen(),
            ] else ...[
              _buildContactInfoLargeScreen(),
            ],
            AboutSmartFoodsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoSmallScreen() {
    return Column(
      children: [
        _buildQrCodeSection(),
        const SizedBox(height: 20),
        _buildAddressSection(),
        const SizedBox(height: 10),
        _buildContactDetailsSection(),
      ],
    );
  }

  Widget _buildContactInfoLargeScreen() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQrCodeSection(),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAddressSection(),
              const SizedBox(height: 10),
              _buildContactDetailsSection(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQrCodeSection() {
    return Container(
      width: 150, // Fixed width for QR code, adjust as needed
      height: 150, // Fixed height for QR code, adjust as needed
      decoration: BoxDecoration(
        border: Border.all(color: Colors.green.shade600, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              'assets/images/smart-food-qr.png', // Replace with your QR code image asset path
              fit: BoxFit.cover,
            ),
            Positioned(
              bottom: 5, // Adjust position as needed
              child: Image.asset(
                'assets/images/smart-food-logo.png', // Small logo to overlay on QR code
                height: 30, // Adjust size as needed
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildContactRow(text: 'P.O.Box 12002', isBold: true),
        _buildContactRow(text: 'Al-Madinah Al-Munawarah Road'),
        _buildContactRow(text: 'Al Mohammadiyyah, Jeddah - 23624,'),
        _buildContactRow(
          text: 'Kingdom of Saudi Arabia',
          isBold: true,
          color: Colors.black, // Darker color for emphasis
        ),
      ],
    );
  }

  Widget _buildContactDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildContactRow(text: 'management@smartfoods-sa.com', isLink: true),
        _buildContactRow(text: 'www.smartfoods-sa.com', isLink: true),
      ],
    );
  }

  Widget _buildContactRow({
    required String text,
    bool isBold = false,
    bool isLink = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: isLink ? Colors.blue.shade700 : (color ?? Colors.black87),
        ),
      ),
    );
  }
}

class AboutSaudiCompany extends StatelessWidget {
  const AboutSaudiCompany({super.key});

  // Helper widgets for text formatting (copied from SmartFoodsPartnerWidget structure)
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.teal.shade700,
        ),
      ),
    );
  }

  Widget _buildParagraph(
    String text, {
    Color? color,
    bool isCoreActivity = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: isCoreActivity ? 16.0 : 0, bottom: 8.0),
      child: Text(
        text,
        textAlign: TextAlign.justify,
        style: GoogleFonts.openSans(
          fontSize: 16,
          height: 1.5,
          color: color ?? Colors.black87,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo and Company Name (Assuming this is handled by the parent _buildPartnerCardSaudi)

          // --- About Us Section ---
          Text(
            'About Us:',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade800, // Matching the image color
            ),
          ),
          _buildParagraph(
            'Afkar & Mafaheem Trading Company S.A.L. Offshore is a concept-creating, marketing, and distribution company based on innovative business ideas and a commitment to delivering value to our clients and communities.',
            color: Colors.green.shade800, // Matching the image color
          ),
          const SizedBox(height: 15),

          // --- Core Activities ---
          Text(
            'Core Activities:',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade800, // Matching the image color
            ),
          ),
          const SizedBox(height: 5),

          // Activity 1
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '-',
                style: GoogleFonts.poppins(
                  color: Colors.green.shade800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildParagraph(
                  'Concept Creation: Developing unique and impactful marketing ideas tailored for gifting and promotional purposes.',
                  isCoreActivity: false,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          // Activity 2
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '-',
                style: GoogleFonts.poppins(
                  color: Colors.green.shade800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildParagraph(
                  'Marketing & Distribution: Specializing in the marketing and distribution of high-demand products, especially those aligned with Islamic values and lifestyle.',
                  isCoreActivity: false,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          // Activity 3
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '-',
                style: GoogleFonts.poppins(
                  color: Colors.green.shade800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildParagraph(
                  'Trading: Engaged in the trading of Islamic items, religious goods, and promotional products.',
                  isCoreActivity: false,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          // Activity 4
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '-',
                style: GoogleFonts.poppins(
                  color: Colors.green.shade800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildParagraph(
                  'Free Gift Distribution: Supporting gifting companies by managing the distribution of promotional items and corporate gifts across multiple markets.',
                  isCoreActivity: false,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // --- Our Mission ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '-',
                style: GoogleFonts.poppins(
                  color: Colors.green.shade800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Our Mission: To serve as a reliable and creative partner in the Islamic product market and gifting sector by offering smart distribution solutions and valuable concepts that enhance brand presence.',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    height: 1.5,
                    color: Colors.green.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // --- Our Vision ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '-',
                style: GoogleFonts.poppins(
                  color: Colors.green.shade800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Our Vision: To be a leading distribution company known for authenticity, creativity, and professionalism, particularly in the field of Islamic goods and promotional gifting',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    height: 1.5,
                    color: Colors.green.shade800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
// class AboutSaudiCompany extends StatelessWidget {
//   const AboutSaudiCompany({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Text(
//           //   'About',
//           //   style: GoogleFonts.poppins(
//           //     fontSize: 26,
//           //     fontWeight: FontWeight.bold,
//           //     color: Colors.green.shade800,
//           //   ),
//           // ),
//           // const SizedBox(height: 20),
//           _buildSectionTitle('Prime Business'),
//           _buildParagraph(
//             'Afkar & Mafaheem Trading Company S.A.L. Offshore is a concept-creating, marketing, and distribution company based on innovative business ideas and a commitment to delivering value to our clients and communities.',
//           ),
//           const SizedBox(height: 20),
//           _buildSectionTitle('Core Activities:'),
//           _buildParagraph(
//             '- Concept Creation: Developing unique and impactful marketing ideas tailored for gifting and promotional purposes.- Marketing & Distribution: Specializing in the marketing and distribution of high-demand products, especially those aligned with Islamic values and lifestyle. - Trading: Engaged in the trading of Islamic items, religious goods, and promotional products.- Free Gift Distribution: Supporting gifting companies by managing the distribution of promotional items and corporate gifts across multiple markets.',
//           ),
//           const SizedBox(height: 20),
//           _buildSectionTitle('Import Business'),
//           _buildParagraph(
//             'We import food and non-food items based on market requirements and customer demand as a service to vulnerable customers and business tactics to break the market price by cutting midway. Generally, we importers & hold inventory and deliver the products to wholesalers\' stores or large end customers (HORECA Base). We operate in a large geographic area, while our clients, the shops, operate in smaller areas.',
//           ),
//           const SizedBox(height: 20),
//           _buildParagraph(
//             'Today, “Smart Foods Trading Co.” mainly refers to kingdom-wide B2B merchants, who are highly specialized in a single commodity category and have a strong logistics organization. Changes in practical conditions such as faster distribution, computerization, and modern marketing have led to changes in their business models.',
//           ),
//           const SizedBox(height: 20),
//           _buildSectionTitle('Export Business'),
//           _buildParagraph(
//             'We export seasonal products such as dates of all kinds (Saudi made), Arabic sweets, Dairy Products, and Saudi-made snacks (our own production), in addition to some non-food items (PET/Plastic containers - Our own products), as well as general Saudi products.',
//           ),
//           const SizedBox(height: 20),
//           _buildSectionTitle('School Feedings via Agents'),
//           _buildParagraph(
//             'Based on the approval and instructions of the Saudi government, we manufacture through our partner companies & imports, school canteen needs (food products) and distribute them to schools with the help of school agents. These agents cover about 3,000 schools throughout the Kingdom of Saudi Arabia.',
//           ),
//           const SizedBox(height: 20),
//           _buildSectionTitle('About Our Partners'),
//           _buildParagraph(
//             'Smart Foods Trading Company is a partner to Marbae Holding Group in Saudi Arabia, Ali Saeed Al-marbae Company (Closed Joint Stock), a leading industrial company focused on long-term investments, was founded by Sheikh Ali Saeed Al-marbae in 1970 AD and grew up at the hands of his sons until today it runs a group of the largest industrial companies in the Middle East, proving its role in the economic development of the Kingdom of Saudi Arabia.',
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8.0),
//       child: Text(
//         title,
//         style: GoogleFonts.poppins(
//           fontSize: 22,
//           fontWeight: FontWeight.bold,
//           color: Colors.teal.shade700,
//         ),
//       ),
//     );
//   }

//   Widget _buildParagraph(String text) {
//     return Text(
//       text,
//       textAlign: TextAlign.justify,
//       style: GoogleFonts.openSans(
//         fontSize: 16,
//         height: 1.5,
//         color: Colors.black87,
//       ),
//     );
//   }
// }

class AboutSmartFoodsSection extends StatelessWidget {
  const AboutSmartFoodsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About Smart Foods Trading',
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.green.shade800,
            ),
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Prime Business'),
          _buildParagraph(
            'Smart Foods Trading promotes and markets a range of specialty products manufactured locally by partner companies, maintains stores, and delivers stock to corporate customers. We also trade with other local companies and import various FMCG products based on local manufacturing companies, commercial, or government requirements.',
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Private Label Business'),
          _buildParagraph(
            'Smart Foods Trading is a company that provides private label assistance to large clients in the Kingdom by helping partner companies grow their businesses and obtaining assistance from global food manufacturing companies. Currently, we are supplying the private label facilities to many customers in GCC and Saudi Arabia.',
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Import Business'),
          _buildParagraph(
            'We import food and non-food items based on market requirements and customer demand as a service to vulnerable customers and business tactics to break the market price by cutting midway. Generally, we importers & hold inventory and deliver the products to wholesalers\' stores or large end customers (HORECA Base). We operate in a large geographic area, while our clients, the shops, operate in smaller areas.',
          ),
          const SizedBox(height: 20),
          _buildParagraph(
            'Today, “Smart Foods Trading Co.” mainly refers to kingdom-wide B2B merchants, who are highly specialized in a single commodity category and have a strong logistics organization. Changes in practical conditions such as faster distribution, computerization, and modern marketing have led to changes in their business models.',
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('Export Business'),
          _buildParagraph(
            'We export seasonal products such as dates of all kinds (Saudi made), Arabic sweets, Dairy Products, and Saudi-made snacks (our own production), in addition to some non-food items (PET/Plastic containers - Our own products), as well as general Saudi products.',
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('School Feedings via Agents'),
          _buildParagraph(
            'Based on the approval and instructions of the Saudi government, we manufacture through our partner companies & imports, school canteen needs (food products) and distribute them to schools with the help of school agents. These agents cover about 3,000 schools throughout the Kingdom of Saudi Arabia.',
          ),
          const SizedBox(height: 20),
          _buildSectionTitle('About Our Partners'),
          _buildParagraph(
            'Smart Foods Trading Company is a partner to Marbae Holding Group in Saudi Arabia, Ali Saeed Al-marbae Company (Closed Joint Stock), a leading industrial company focused on long-term investments, was founded by Sheikh Ali Saeed Al-marbae in 1970 AD and grew up at the hands of his sons until today it runs a group of the largest industrial companies in the Middle East, proving its role in the economic development of the Kingdom of Saudi Arabia.',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.teal.shade700,
        ),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Text(
      text,
      textAlign: TextAlign.justify,
      style: GoogleFonts.openSans(
        fontSize: 16,
        height: 1.5,
        color: Colors.black87,
      ),
    );
  }
}
