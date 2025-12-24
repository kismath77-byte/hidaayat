import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart'; // For opening invoice links
import 'package:firebase_auth/firebase_auth.dart'; // <--- NEW: Firebase Auth
import 'package:cloud_firestore/cloud_firestore.dart'; // <--- NEW: Firestore

// Import your localization and provider
import '../l10n/app_localizations.dart';
import '../locale_provider.dart';
import '../main.dart';
import 'package:hidaayat/pages/cardstore/add_payment_card_dialog.dart'; // Assuming this import is correct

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
  // Brand Color for consistency
  static const Color _primaryBrandColor = Color.fromARGB(255, 24, 120, 115);

  final GlobalKey _secKeyAboutus = GlobalKey();
  // --- NEW: User Data and Controllers ---
  Map<String, dynamic>? _userData;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  String _email = '';
  String _userId = '';
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileNumberController.dispose();
    super.dispose();
  }

  // Utility to show snackbar messages
  void _showSnackBar(String message, {Color backgroundColor = Colors.red}) {
    // Check if the context is mounted before showing SnackBar
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  // --- NEW: Fetch Data from Firestore ---
  void _fetchUserData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Handle case where user is not logged in (e.g., redirect)
      _showSnackBar(
        'User not logged in. Redirecting...',
        backgroundColor: Colors.orange,
      );
      // In a real app, you would navigate to your main/login screen here.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    _userId = user.uid;

    // Listen for real-time updates to the user document
    FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .snapshots()
        .listen(
          (snapshot) {
            if (snapshot.exists) {
              final data = snapshot.data()!;
              if (mounted) {
                setState(() {
                  _userData = data;
                  // Set text controllers with fetched data
                  _nameController.text = data['name'] ?? '';
                  _mobileNumberController.text = data['mobileNumber'] ?? '';
                  _email = data['email'] ?? 'N/A';
                  _isLoading = false;
                });
              }
            } else {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
              print('User document not found in Firestore.');
            }
          },
          onError: (error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
              _showSnackBar('Error fetching user data: $error');
            }
          },
        );
  }

  // --- NEW: Update Data to Firestore ---
  Future<void> _updateProfileChanges() async {
    if (_isSaving || _userId.isEmpty) return;

    final newMobileNumber = _mobileNumberController.text.trim();
    final newName = _nameController.text.trim();

    if (newName.isEmpty) {
      _showSnackBar('Name cannot be empty.', backgroundColor: Colors.orange);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance.collection('users').doc(_userId).update({
        'name': newName,
        'mobileNumber': newMobileNumber,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      _showSnackBar(
        'Profile updated successfully!',
        backgroundColor: _primaryBrandColor,
      );
    } catch (e) {
      _showSnackBar('Failed to update profile: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // --- DUMMY DATA --- (Keep existing dummy data for other sections)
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

  // --- Section Card Builder (Reused from existing file structure) ---
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget content,
    Widget? trailing,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 16),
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
                    Icon(icon, color: color.darken(30), size: 24),
                    const SizedBox(width: 8),
                    Text(
                      title.toUpperCase(),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: color.darken(30),
                      ),
                    ),
                  ],
                ),
                if (trailing != null) trailing,
              ],
            ),
            const Divider(height: 20, thickness: 1),
            content,
          ],
        ),
      ),
    );
  }

  // --- NEW SECTION: Profile Details ---
  Widget _buildProfileDetails() {
    return _buildSectionCard(
      title: 'Profile Details',
      icon: Icons.person_outline,
      color: _primaryBrandColor,
      content:
          _isLoading
              ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _primaryBrandColor,
                    ),
                  ),
                ),
              )
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name Field (Editable)
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Email Field (Frozen/Read-only)
                  TextFormField(
                    controller: TextEditingController(text: _email),
                    readOnly: true, // Freeze the email field
                    style: const TextStyle(color: Colors.grey),
                    decoration: InputDecoration(
                      labelText: 'Email (Read-Only)',
                      prefixIcon: const Icon(Icons.email),
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor:
                          Colors
                              .grey
                              .shade100, // Visually indicate it's read-only
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Mobile Number Field (Editable)
                  TextFormField(
                    controller: _mobileNumberController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Mobile Number',
                      prefixIcon: Icon(Icons.phone),
                      hintText: 'Enter your mobile number',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _updateProfileChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryBrandColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 5,
                      ),
                      child:
                          _isSaving
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : const Text(
                                'Save Profile Changes',
                                style: TextStyle(fontSize: 16),
                              ),
                    ),
                  ),
                ],
              ),
    );
  }

  // --- Existing Widget Builders (simplified) ---
  Widget _buildTransactionDetails() {
    // ... (Your existing _buildTransactionDetails logic)
    return _buildSectionCard(
      title: 'Transaction Details',
      icon: FontAwesomeIcons.dollarSign,
      color: Colors.teal,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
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

  Widget _buildInvoiceDetails() {
    // ... (Your existing _buildInvoiceDetails logic)
    return _buildSectionCard(
      title: 'Invoice Details',
      icon: FontAwesomeIcons.receipt,
      color: Colors.orange,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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

  Widget _buildLanguageSetting() {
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
    // ... (Your existing _buildLanguageSetting logic)
    return _buildSectionCard(
      title: 'Language Setting',
      icon: Icons.language,
      color: Colors.blueGrey,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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

  Widget _buildPaymentMethods() {
    // ... (Your existing _buildPaymentMethods logic)
    return _buildSectionCard(
      title: 'Payment Methods',
      icon: Icons.credit_card,
      color: Colors.purple,
      // content: const Text("Payment methods list goes here..."),
      trailing: TextButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text("Add Card"),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                showCardDialog(context);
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

  // --- Main Build Method and Layouts ---

  void showCardDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        final localeProvider = Provider.of<LocaleProvider>(
          context,
          listen: false,
        );

        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectLanguage),
          content: SingleChildScrollView(child: AddPaymentCardDialog()),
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

  @override
  Widget build(BuildContext context) {
    // final isMobile = MediaQuery.of(context).size.width < 600;

    final screenWidth = MediaQuery.of(context).size.width;
    // Define a responsive breakpoint. Adjust as needed for your design.
    final bool isMobile =
        screenWidth < 700; // Increased breakpoint for better layout on tablets

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: NavBar(_secKeyAboutus),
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
        _buildProfileDetails(), // <--- NEW: Profile at the top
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
