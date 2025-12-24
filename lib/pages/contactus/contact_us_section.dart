import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // For tel:
import 'email_compose_dialog.dart'; // Import the email dialog

class ContactUsSection extends StatelessWidget {
  const ContactUsSection({super.key});

  final String _companyEmail = 'support@hidaayat.com'; // Your company's email
  final String _companyPhone =
      '+94771234567'; // Your company's phone number (with country code)

  // Function to show the email composing dialog
  void _showEmailComposeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return EmailComposeDialog(recipientEmail: _companyEmail);
      },
    );
  }

  // Function to launch the phone dialer
  Future<void> _makePhoneCall(BuildContext context, String phoneNumber) async {
    // Added BuildContext context here
    final Uri launchUri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      // Correct way to check if context is still valid in a StatelessWidget
      if (context.mounted) {
        // <--- CORRECTED LINE
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not launch phone dialer.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 600;

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Get in Touch",
                style: TextStyle(
                  fontSize: isMobile ? 24 : 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                width:
                    double
                        .infinity, //isMobile ? double.infinity : constraints.maxWidth * 0.6,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: Colors.brown.shade50,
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Have questions or need assistance? Contact us!",
                      style: TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 74, 74, 74),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    // Email Button
                    ElevatedButton.icon(
                      onPressed: () => _showEmailComposeDialog(context),
                      icon: const Icon(Icons.email),
                      label: Text('Email Us: $_companyEmail'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 20 : 30,
                          vertical: isMobile ? 12 : 16,
                        ),
                        textStyle: TextStyle(fontSize: isMobile ? 14 : 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    // Direct Call Button
                    ElevatedButton.icon(
                      onPressed:
                          () => _makePhoneCall(
                            context,
                            _companyPhone,
                          ), // Pass context here
                      icon: const Icon(Icons.phone),
                      label: Text('Call Us: $_companyPhone'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown.shade600,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 20 : 30,
                          vertical: isMobile ? 12 : 16,
                        ),
                        textStyle: TextStyle(fontSize: isMobile ? 14 : 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
