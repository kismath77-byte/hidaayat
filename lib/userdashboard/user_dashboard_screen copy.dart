import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart'; // For opening invoice links

// Import your localization and provider
import '../l10n/app_localizations.dart';
import '../locale_provider.dart';
import '../main.dart';

// Import your main home screen for logout navigation
// Replace 'your_main_home_screen.dart' with the actual path to your main logged-out screen

// --- Dummy Data Models ---
class Transaction {
  final String id;
  final String description;
  final double amount;
  final DateTime date;
  final String status;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.status,
  });
}

class Invoice {
  final String id;
  final double totalAmount;
  final DateTime date;
  final String status;
  final String link; // For viewing invoice

  Invoice({
    required this.id,
    required this.totalAmount,
    required this.date,
    required this.status,
    required this.link,
  });
}

class PaymentMethod {
  final String type; // e.g., 'Visa', 'MasterCard', 'PayPal'
  final String lastFourDigits;
  final String expiryDate; // MM/YY
  final String cardHolderName;

  PaymentMethod({
    required this.type,
    required this.lastFourDigits,
    required this.expiryDate,
    required this.cardHolderName,
  });
}

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({Key? key}) : super(key: key);

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  // Your brand color
  static const Color _primaryBrandColor = Color.fromARGB(255, 24, 120, 115);

  // --- Dummy Data (In a real app, this would come from an API/backend) ---
  final List<Transaction> _transactions = [
    Transaction(
      id: 'TXN001',
      description: 'Donation for Water Well',
      amount: 150.00,
      date: DateTime(2025, 4, 15),
      status: 'Completed',
    ),
    Transaction(
      id: 'TXN002',
      description: 'Ramadan Food Pack',
      amount: 75.00,
      date: DateTime(2025, 3, 20),
      status: 'Completed',
    ),
    Transaction(
      id: 'TXN003',
      description: 'Zakat Payment',
      amount: 300.00,
      date: DateTime(2025, 2, 10),
      status: 'Pending',
    ),
    Transaction(
      id: 'TXN004',
      description: 'Orphan Sponsorship',
      amount: 100.00,
      date: DateTime(2025, 1, 5),
      status: 'Completed',
    ),
  ];

  final List<Invoice> _invoices = [
    Invoice(
      id: 'INV001',
      totalAmount: 150.00,
      date: DateTime(2025, 4, 15),
      status: 'Paid',
      link: 'https://example.com/invoice/inv001',
    ),
    Invoice(
      id: 'INV002',
      totalAmount: 75.00,
      date: DateTime(2025, 3, 20),
      status: 'Paid',
      link: 'https://example.com/invoice/inv002',
    ),
    Invoice(
      id: 'INV003',
      totalAmount: 300.00,
      date: DateTime(2025, 2, 10),
      status: 'Due',
      link: 'https://example.com/invoice/inv003',
    ),
  ];

  final List<PaymentMethod> _paymentMethods = [
    PaymentMethod(
      type: 'Visa',
      lastFourDigits: '1234',
      expiryDate: '12/26',
      cardHolderName: 'John Doe',
    ),
    PaymentMethod(
      type: 'MasterCard',
      lastFourDigits: '5678',
      expiryDate: '08/28',
      cardHolderName: 'John Doe',
    ),
    PaymentMethod(
      type: 'PayPal',
      lastFourDigits: 'N/A',
      expiryDate: 'N/A',
      cardHolderName: 'john.doe@example.com',
    ),
  ];

  // --- Methods ---

  // Function to show the language picker dialog
  void _showLanguagePicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        final localeProvider = Provider.of<LocaleProvider>(
          context,
          listen: false,
        );

        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectLanguage),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  AppLocalizations.supportedLocales.map((locale) {
                    String flagImagePath =
                        'assets/flags/flag_${locale.languageCode}.png';
                    String languageName;

                    // Display language names in English for consistency in the picker
                    if (locale.languageCode == 'en') {
                      languageName = 'English';
                    } else if (locale.languageCode == 'es') {
                      languageName = 'Spanish';
                    } else if (locale.languageCode == 'fr') {
                      languageName = 'French';
                    } else {
                      languageName =
                          locale.languageCode; // Fallback for other languages
                    }

                    return ListTile(
                      leading: Image.asset(
                        flagImagePath,
                        width: 24,
                        height: 24,
                        errorBuilder:
                            (context, error, stackTrace) =>
                                const Icon(Icons.language),
                      ),
                      title: Text(languageName),
                      onTap: () {
                        localeProvider.setLocale(locale);
                        Navigator.of(dialogContext).pop();
                      },
                    );
                  }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
          ],
        );
      },
    );
  }

  // Function to handle logout
  void _logout() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    // In a real app, you would clear user session data (e.g., tokens) here
    // For this example, we simply navigate back to the main app entry point
    // Navigator.pushAndRemoveUntil(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => MyApp(),
    //   ), // Navigate back to your main app entry
    //   (Route<dynamic> route) =>
    //       false, // Remove all previous routes from the stack
    // );
    await pref.setString('uid', "");
    context.go("/logout");
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('You have been logged out.')));
  }

  // Function to launch URL (for invoices)
  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open $urlString')));
    }
  }

  // --- Helper Widgets for Dashboard Sections ---

  // Builds a consistent header for each section
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: _primaryBrandColor.darken(
            20,
          ), // Use a slightly darker shade of brand color
        ),
      ),
    );
  }

  // Builds a consistent card container for each section
  Widget _buildCard({required Widget child, double? width, double? height}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(8.0),
      child: Container(
        width: width,
        height:
            height, // Height can be constrained if needed, otherwise it will size to content
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      ),
    );
  }

  // Section for Transaction Details
  Widget _buildTransactionDetails() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Recent Transactions'),
          if (_transactions.isEmpty)
            const Text(
              'No transactions found.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ListView.builder(
              shrinkWrap:
                  true, // Important for ListView inside Column/SingleChildScrollView
              physics:
                  const NeverScrollableScrollPhysics(), // Disable inner scrolling
              itemCount: _transactions.length,
              itemBuilder: (context, index) {
                final txn = _transactions[index];
                return ListTile(
                  leading: Icon(Icons.receipt_long, color: _primaryBrandColor),
                  title: Text(
                    txn.description,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${txn.date.toLocal().toString().split(' ')[0]} - ${txn.status}',
                  ),
                  trailing: Text(
                    '\$${txn.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color:
                          txn.status == 'Pending'
                              ? Colors.orange
                              : Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // Section for Invoice Details
  Widget _buildInvoiceDetails() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Invoices'),
          if (_invoices.isEmpty)
            const Text(
              'No invoices found.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _invoices.length,
              itemBuilder: (context, index) {
                final invoice = _invoices[index];
                return ListTile(
                  leading: Icon(
                    Icons.insert_drive_file,
                    color: _primaryBrandColor,
                  ),
                  title: Text(
                    'Invoice #${invoice.id}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${invoice.date.toLocal().toString().split(' ')[0]} - ${invoice.status}',
                  ),
                  trailing: TextButton(
                    onPressed: () => _launchUrl(invoice.link),
                    child: Text(
                      'View',
                      style: TextStyle(
                        color: _primaryBrandColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // Section for Default Language Setting
  Widget _buildLanguageSetting() {
    // Get current locale from Provider
    final localeProvider = Provider.of<LocaleProvider>(context);
    final currentLocale =
        localeProvider.locale ?? Localizations.localeOf(context);

    // Determine the flag image path and display name
    String flagImagePath =
        'assets/flags/flag_${currentLocale.languageCode}.png';
    String languageName;
    if (currentLocale.languageCode == 'en') {
      languageName = 'English';
    } else if (currentLocale.languageCode == 'es') {
      languageName = 'Spanish';
    } else if (currentLocale.languageCode == 'fr') {
      languageName = 'French';
    } else {
      languageName =
          currentLocale.languageCode
              .toUpperCase(); // Fallback for other languages
    }

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Default Language'),
          ListTile(
            leading: Image.asset(
              flagImagePath,
              width: 30, // Larger flag for dashboard
              height: 30,
              errorBuilder:
                  (context, error, stackTrace) =>
                      const Icon(Icons.language, size: 30),
            ),
            title: Text(
              languageName,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            trailing: Icon(Icons.edit, color: _primaryBrandColor),
            onTap:
                () => _showLanguagePicker(
                  context,
                ), // Re-use the language picker dialog
          ),
        ],
      ),
    );
  }

  // Section for Saved Payment Methods
  Widget _buildPaymentMethods() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Saved Payment Methods'),
          if (_paymentMethods.isEmpty)
            const Text(
              'No payment methods saved.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _paymentMethods.length,
              itemBuilder: (context, index) {
                final method = _paymentMethods[index];
                IconData cardIcon;
                // Assign appropriate icon based on card type
                if (method.type == 'Visa') {
                  cardIcon = FontAwesomeIcons.ccVisa;
                } else if (method.type == 'MasterCard') {
                  cardIcon = FontAwesomeIcons.ccMastercard;
                } else if (method.type == 'PayPal') {
                  cardIcon = FontAwesomeIcons.paypal;
                } else {
                  cardIcon = Icons.credit_card; // Generic fallback
                }

                return ListTile(
                  leading: Icon(cardIcon, color: _primaryBrandColor),
                  title: Text(
                    '${method.type} ending in ${method.lastFourDigits}',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text('Expires: ${method.expiryDate}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () {
                      // Implement actual delete logic (e.g., API call, update state)
                      print(
                        'Delete ${method.type} ending in ${method.lastFourDigits}',
                      );
                      // For demo: remove from list
                      setState(() {
                        _paymentMethods.removeAt(index);
                      });
                    },
                  ),
                );
              },
            ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.center,
            child: ElevatedButton.icon(
              onPressed: () {
                // Implement navigation to an "Add Payment Method" screen/dialog
                print('Add new payment method');
              },
              icon: const Icon(Icons.add_card),
              label: const Text('Add New Card'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBrandColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Define a responsive breakpoint. Adjust as needed for your design.
    final bool isMobile =
        screenWidth < 700; // Increased breakpoint for better layout on tablets

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Dashboard',
          style: TextStyle(
            color: _primaryBrandColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(
          color: _primaryBrandColor,
        ), // For back button if any
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
            color: _primaryBrandColor,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child:
              isMobile
                  ? _buildMobileLayout() // Stacked layout for mobile
                  : _buildDesktopLayout(), // Grid/column layout for desktop/wider screens
        ),
      ),
    );
  }

  // --- Responsive Layout Builders ---
  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTransactionDetails(),
        _buildInvoiceDetails(),
        _buildLanguageSetting(),
        _buildPaymentMethods(),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildTransactionDetails()),
            Expanded(child: _buildInvoiceDetails()),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildLanguageSetting()),
            Expanded(child: _buildPaymentMethods()),
          ],
        ),
      ],
    );
  }
}

// --- Extension to darken colors (for section headers) ---
extension ColorExtension on Color {
  Color darken(int percent) {
    assert(percent >= 0 && percent <= 100);
    final int f = 100 - percent;
    return Color.fromARGB(
      alpha,
      (red * f ~/ 100),
      (green * f ~/ 100),
      (blue * f ~/ 100),
    );
  }
}
