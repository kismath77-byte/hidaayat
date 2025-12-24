import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hidaayat/pages/cardstore/add_payment_card_dialog.dart';

// Import your localization and provider
import '../l10n/app_localizations.dart';
import '../locale_provider.dart';
import 'edit_profile_dialog.dart'; // Assuming this provides the MainScreen route

// NOTE: Dummy Data Models are kept here. UserProfileModel is now imported.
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

// --- Main Screen Widget ---
class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  static const Color _primaryBrandColor = Color.fromARGB(255, 24, 120, 115);

  // Initial State: We must initialize _userProfile, assuming it is loaded during init.
  // This dummy data is replaced by real data fetching (see _initializeProfileData)
  UserProfileModel _userProfile = UserProfileModel(
    uid: 'loading',
    email: 'loading@example.com',
    displayName: 'Loading...',
    mobileNumber: 'Loading...',
    address: 'Loading...',
    photoURL: '',
  );

  // --- Dummy Data ---
  final List<Transaction> _transactions = [
    Transaction(
      id: 'T1001',
      description: 'Monthly Subscription',
      amount: 19.99,
      date: DateTime(2025, 10, 1),
      status: 'Completed',
    ),
    Transaction(
      id: 'T1002',
      description: 'Extra Storage Upgrade',
      amount: 5.00,
      date: DateTime(2025, 9, 15),
      status: 'Completed',
    ),
  ];

  final List<Invoice> _invoices = [
    Invoice(
      id: 'INV-001',
      totalAmount: 19.99,
      date: DateTime(2025, 10, 1),
      status: 'Paid',
      link: 'https://example.com/invoice/001',
    ),
    Invoice(
      id: 'INV-002',
      totalAmount: 19.99,
      date: DateTime(2025, 9, 1),
      status: 'Paid',
      link: 'https://example.com/invoice/002',
    ),
  ];

  final List<PaymentMethod> _paymentMethods = [
    PaymentMethod(
      type: 'Visa',
      lastFourDigits: '1234',
      expiryDate: '12/28',
      cardHolderName: 'John Doe',
    ),
    PaymentMethod(
      type: 'PayPal',
      lastFourDigits: '****',
      expiryDate: 'N/A',
      cardHolderName: 'John Doe',
    ),
  ];
  // --- End Dummy Data ---

  @override
  void initState() {
    super.initState();
    _initializeProfileData();
  }

  // --- Profile Data Initialization (Simulated) ---
  // In a real app, this would fetch from Firestore. For now, it uses dummy data.
  void _initializeProfileData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // 1. Fetch user data from Firebase Auth
      final email = user.email ?? 'No Email';
      final displayName = user.displayName ?? 'Hidaayat User';

      // 2. Simulate fetching custom data from Firestore
      // In a real app, you would use:
      // final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      // final data = doc.data();

      var dataN = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .then((v) => v.data());

      // Placeholder data
      final data = {
        'mobileNumber': '555-1234',
        'address': '123 Car Passport Lane, FL, 12345',
      };

      if (mounted) {
        setState(() {
          _userProfile = UserProfileModel.fromFirestore(user, dataN);
        });
      }
    }
  }

  // --- NEW: Function to show the Edit Profile Dialog ---
  void _showEditProfileDialog() {
    showDialog<UserProfileModel>(
      context: context,
      builder: (BuildContext context) {
        // Pass the current profile and the callback function
        return EditProfileDialog(
          userProfile: _userProfile,
          // This callback is executed when the user successfully saves changes in the dialog
          onProfileUpdated: (updatedProfile) {
            // Update the state in the dashboard to reflect the new data immediately
            setState(() {
              _userProfile = updatedProfile;
            });
            Navigator.of(context).pop(); // Close the dialog
          },
        );
      },
    );
  }

  // --- UI Component Builders ---

  // Build the header card for user profile details
  Widget _buildProfileDetails() {
    final appLocalizations = AppLocalizations.of(context)!;

    return _buildDashboardSection(
      title: 'Profile Details',
      icon: Icons.person_outline,
      // Add the Edit button here
      trailingWidget: IconButton(
        icon: const Icon(Icons.edit, color: _primaryBrandColor, size: 20),
        onPressed: _showEditProfileDialog, // Call the new dialog function
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Name', _userProfile.displayName, Icons.badge_outlined),
          _buildInfoRow('Email', _userProfile.email, Icons.email_outlined),
          _buildInfoRow(
            'Phone',
            _userProfile.mobileNumber,
            Icons.phone_outlined,
          ),
          _buildInfoRow(
            'Address',
            _userProfile.address,
            Icons.location_on_outlined,
          ),
          const SizedBox(height: 16),
          // _buildLogoutButton(appLocalizations),
        ],
      ),
    );
  }

  // Helper for displaying a single row of info
  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label:',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build the Transaction History section
  Widget _buildTransactionDetails() {
    final appLocalizations = AppLocalizations.of(context)!;
    return _buildDashboardSection(
      title: 'Transaction History',
      icon: Icons.receipt_long_outlined,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _transactions.length,
        itemBuilder: (context, index) {
          final transaction = _transactions[index];
          return ListTile(
            leading: Icon(
              transaction.status == 'Completed'
                  ? Icons.check_circle_outline
                  : Icons.pending_actions,
              color:
                  transaction.status == 'Completed'
                      ? Colors.green.shade700
                      : Colors.amber.shade700,
            ),
            title: Text(
              transaction.description,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${transaction.date.toLocal().toString().split(' ')[0]} - ${transaction.status}',
            ),
            trailing: Text(
              '\$${transaction.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16, color: Colors.redAccent),
            ),
          );
        },
      ),
    );
  }

  // Build the Invoices section
  Widget _buildInvoiceDetails() {
    final appLocalizations = AppLocalizations.of(context)!;
    return _buildDashboardSection(
      title: 'Invoices',
      icon: Icons.description_outlined,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _invoices.length,
        itemBuilder: (context, index) {
          final invoice = _invoices[index];
          return ListTile(
            leading: const Icon(
              Icons.picture_as_pdf,
              color: _primaryBrandColor,
            ),
            title: Text(
              'Invoice ${invoice.id}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${invoice.date.toLocal().toString().split(' ')[0]} - ${invoice.status}',
            ),
            trailing: TextButton(
              onPressed: () => _launchUrl(invoice.link),
              child: const Text('View'),
            ),
          );
        },
      ),
    );
  }

  // Build the Language Setting section
  Widget _buildLanguageSetting() {
    final appLocalizations = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final currentLanguage = localeProvider.locale?.languageCode;

    return _buildDashboardSection(
      title: 'Language Settings',
      icon: Icons.language_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            title: Text('Current Language:'),
            trailing: DropdownButton<String>(
              value: currentLanguage,
              items:
                  AppLocalizations.supportedLocales.map((Locale locale) {
                    // Example of getting a user-friendly name, you might need a map
                    final name =
                        locale.languageCode == 'en' ? 'English' : 'Arabic';
                    return DropdownMenuItem<String>(
                      value: locale.languageCode,
                      child: Text(name),
                    );
                  }).toList(),
              onChanged: (String? newLocaleCode) {
                if (newLocaleCode != null) {
                  localeProvider.setLocale(Locale(newLocaleCode));
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // Build the Payment Methods section
  Widget _buildPaymentMethods() {
    final appLocalizations = AppLocalizations.of(context)!;
    return _buildDashboardSection(
      title: 'Payment Methods',
      icon: Icons.credit_card_outlined,
      trailingWidget: TextButton.icon(
        icon: const Icon(Icons.add, size: 20),
        label: Text('Add New'),
        onPressed: () => _showAddPaymentCardDialog(context),
        style: TextButton.styleFrom(foregroundColor: _primaryBrandColor),
      ),
      child: Column(
        children:
            _paymentMethods.map((method) {
              return ListTile(
                leading: Icon(
                  method.type == 'Visa'
                      ? FontAwesomeIcons.ccVisa
                      : method.type == 'MasterCard'
                      ? FontAwesomeIcons.ccMastercard
                      : Icons.account_balance_wallet_outlined,
                  color: Colors.blueGrey.shade700,
                ),
                title: Text(
                  '${method.type} ending in ${method.lastFourDigits}',
                ),
                subtitle: Text('Expires: ${method.expiryDate}'),
                trailing: const Icon(Icons.more_vert), // Options menu
              );
            }).toList(),
      ),
    );
  }

  // Generic card wrapper for dashboard sections
  Widget _buildDashboardSection({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailingWidget,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: _primaryBrandColor),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _primaryBrandColor.darken(20),
                      ),
                    ),
                  ],
                ),
                if (trailingWidget != null) trailingWidget,
              ],
            ),
            const Divider(height: 20, thickness: 1),
            child,
          ],
        ),
      ),
    );
  }

  // Utility to launch external URL
  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      // Handle error in a real app
      print('Could not launch $url');
    }
  }

  // Utility to show the payment card dialog
  void _showAddPaymentCardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddPaymentCardDialog(),
    );
  }

  // --- Main Build Method and Layouts ---

  @override
  Widget build(BuildContext context) {
    // Check screen width for responsiveness
    final isMobile = MediaQuery.of(context).size.width < 800;
    final appLocalizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'User Dashboard',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: _primaryBrandColor,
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

  // --- Responsive Layout Builders ---\
  // Now includes the Profile Details widget
  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProfileDetails(), // Profile at the top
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
        // New Row for Profile Details (taking full width)
        Row(children: [Expanded(child: _buildProfileDetails())]),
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
