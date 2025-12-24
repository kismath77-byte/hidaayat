import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Firebase Auth for current user
import 'package:flutter/foundation.dart'; // For kDebugMode
import 'package:hidaayat/pages/cardstore/add_payment_card_dialog.dart';

// Import your localization and provider
import '../l10n/app_localizations.dart';
import '../locale_provider.dart';
import '../main.dart';
import 'edit_profile_dialog.dart'; // Assuming this provides the MainScreen route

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

// --- Dummy Data ---
final List<Transaction> dummyTransactions = [
  Transaction(
    id: 'T001',
    description: 'Monthly Subscription',
    amount: 19.99,
    date: DateTime.now().subtract(const Duration(days: 5)),
    status: 'Completed',
  ),
  Transaction(
    id: 'T002',
    description: 'Add-on Service',
    amount: 9.99,
    date: DateTime.now().subtract(const Duration(days: 15)),
    status: 'Completed',
  ),
  Transaction(
    id: 'T003',
    description: 'Upgrade Fee',
    amount: 49.99,
    date: DateTime.now().subtract(const Duration(days: 30)),
    status: 'Pending',
  ),
];

final List<Invoice> dummyInvoices = [
  Invoice(
    id: 'INV001',
    totalAmount: 19.99,
    date: DateTime.now().subtract(const Duration(days: 35)),
    status: 'Paid',
    link: 'https://example.com/invoice/001',
  ),
  Invoice(
    id: 'INV002',
    totalAmount: 15.00,
    date: DateTime.now().subtract(const Duration(days: 65)),
    status: 'Paid',
    link: 'https://example.com/invoice/002',
  ),
];

final List<PaymentMethod> dummyPaymentMethods = [
  PaymentMethod(
    type: 'Visa',
    lastFourDigits: '1234',
    expiryDate: '12/26',
    cardHolderName: 'John Doe',
  ),
  PaymentMethod(
    type: 'MasterCard',
    lastFourDigits: '5678',
    expiryDate: '08/25',
    cardHolderName: 'John Doe',
  ),
];

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  // Use a constant color defined centrally
  static const Color _primaryBrandColor = Color.fromARGB(255, 24, 120, 115);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _currentUser;

  // State to hold user data for the profile card
  String _displayName = 'Loading...';
  String _email = 'Loading...';
  String? _photoUrl, _phonenumber = '';

  UserProfileModel _userProfile = UserProfileModel(
    uid: 'loading',
    email: 'loading@example.com',
    displayName: 'Loading...',
    mobileNumber: 'Loading...',
    address: 'Loading...',
    photoURL: '',
  );

  @override
  void initState() {
    super.initState();
    // Fetch initial user data
    _currentUser = _auth.currentUser;
    if (_currentUser != null) {
      _displayName =
          _currentUser!.displayName ??
          'User ID: ${_currentUser!.uid.substring(0, 8)}...';
      _email = _currentUser!.email ?? 'Email not available';
      _photoUrl = _currentUser!.photoURL;
      _phonenumber = _currentUser!.phoneNumber;
    }

    // In a real app, you would listen to auth state changes and perhaps fetch
    // more user data from Firestore here to update the profile details.
  }

  // Helper method for consistent card structure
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

  // Helper method for consistent section header style (reduced font size)
  Widget _buildSectionHeader(String title, Color headerColor) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 8.0,
      ), // Reduced vertical padding
      decoration: BoxDecoration(
        color: headerColor.darken(10).withOpacity(0.05),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
        border: Border(
          bottom: BorderSide(
            color: headerColor.darken(10).withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      width: double.infinity,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16, // Reduced font size
          fontWeight: FontWeight.bold,
          color: headerColor.darken(30),
        ),
      ),
    );
  }

  // Widget _buildProfileDetails() {
  //   final appLocalizations = AppLocalizations.of(context)!;

  //   return _buildDashboardSection(
  //     title:
  //         appLocalizations.translate('profile_details_title') ??
  //         'Profile Details',
  //     icon: Icons.person_outline,
  //     // Add the Edit button here
  //     trailingWidget: IconButton(
  //       icon: const Icon(Icons.edit, color: _primaryBrandColor, size: 20),
  //       onPressed: _showEditProfileDialog, // Call the new dialog function
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _buildInfoRow('Name', _userProfile.displayName, Icons.badge_outlined),
  //         _buildInfoRow('Email', _userProfile.email, Icons.email_outlined),
  //         _buildInfoRow(
  //           'Phone',
  //           _userProfile.phoneNumber,
  //           Icons.phone_outlined,
  //         ),
  //         _buildInfoRow(
  //           'Address',
  //           _userProfile.address,
  //           Icons.location_on_outlined,
  //         ),
  //         const SizedBox(height: 16),
  //         _buildLogoutButton(appLocalizations),
  //       ],
  //     ),
  //   );
  // }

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

  // --- NEW: Profile Details Widget (Includes Picture) ---
  Widget _buildProfileDetails() {
    final String photoUrl =
        _photoUrl ??
        'https://placehold.co/100x100/39A8A5/ffffff?text=U'; // Placeholder URL

    return _buildSectionCard(
      title: 'Profile Details',
      icon: Icons.person,
      color: _primaryBrandColor,
      content: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 8.0,
        ), // Tighter vertical padding
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 36, // Slightly larger profile picture
              backgroundColor: _primaryBrandColor.withOpacity(0.1),
              backgroundImage: NetworkImage(photoUrl),
              onBackgroundImageError: (exception, stackTrace) {
                if (kDebugMode) {
                  print('Error loading profile image: $exception');
                }
              },
              child:
                  _photoUrl == null
                      ? Icon(
                        Icons.person_rounded,
                        size: 36,
                        color: _primaryBrandColor,
                      )
                      : null,
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayName,
                  style: const TextStyle(
                    fontSize:
                        16, // Slightly larger for the name, but still compact
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _email,
                  style: TextStyle(
                    fontSize: 13, // Smallest for detail text
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  _phonenumber == null ? "" : _phonenumber.toString(),
                  style: TextStyle(
                    fontSize: 13, // Smallest for detail text
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    // TODO: Implement navigation to Edit Profile screen
                    // ScaffoldMessenger.of(context).showSnackBar(
                    //   const SnackBar(content: Text('Edit Profile Pressed')),
                    // );
                    _showEditProfileDialog();
                  },
                  icon: const Icon(Icons.edit, size: 14), // Smaller icon
                  label: const Text(
                    'Edit Profile',
                    style: TextStyle(fontSize: 13), // Smaller button text
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Logout button
            // TextButton.icon(
            //   onPressed: _handleLogout,
            //   icon: const Icon(
            //     Icons.logout,
            //     size: 16,
            //     color: Colors.red,
            //   ), // Smaller icon
            //   label: const Text(
            //     'Logout',
            //     style: TextStyle(
            //       color: Colors.red,
            //       fontSize: 14,
            //     ), // Standard button text size
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  // --- Content Widgets ---

  Widget _buildTransactionDetails() {
    return _buildSectionCard(
      title: 'Recent Transactions',
      icon: FontAwesomeIcons.dollarSign,
      color: Colors.teal,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            dummyTransactions.take(2).map((tx) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.description,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ), // Reduced font size
                        ),
                        Text(
                          '${tx.date.day}/${tx.date.month}/${tx.date.year}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ), // Detail text size
                        ),
                      ],
                    ),
                    Text(
                      '\$${tx.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14, // Reduced font size
                        color:
                            tx.status == 'Completed'
                                ? Colors.green[700]
                                : Colors.orange[700],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildInvoiceDetails() {
    return _buildSectionCard(
      title: 'Invoices',
      icon: FontAwesomeIcons.fileInvoice,
      color: Colors.orange,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            dummyInvoices.take(2).map((invoice) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Invoice #${invoice.id.substring(3)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ), // Reduced font size
                        ),
                        Text(
                          'Amount: \$${invoice.totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ), // Detail text size
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => _launchUrl(invoice.link),
                      child: const Text(
                        'View PDF',
                        style: TextStyle(fontSize: 13),
                      ), // Reduced button text
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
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
    return _buildSectionCard(
      title: 'Payment Methods',
      icon: Icons.credit_card,
      color: Colors.purple,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...dummyPaymentMethods.map((method) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 6.0,
              ), // Tighter vertical spacing
              child: Row(
                children: [
                  Icon(
                    _getCardIcon(method.type),
                    size: 18,
                    color: Colors.grey[700],
                  ), // Reduced icon size
                  const SizedBox(width: 10),
                  Text(
                    '${method.type} ending in ${method.lastFourDigits}',
                    style: const TextStyle(fontSize: 14), // Reduced font size
                  ),
                  const Spacer(),
                  Text(
                    'Exp: ${method.expiryDate}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ), // Detail text size
                  ),
                ],
              ),
            );
          }).toList(),
          const Divider(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _showAddPaymentDialog,
              icon: const Icon(Icons.add, size: 16), // Reduced icon size
              label: const Text(
                'Add New Card',
                style: TextStyle(fontSize: 14),
              ), // Reduced button text size
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBrandColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ), // Reduced padding for smaller button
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

  // Helper function to determine card icon
  IconData _getCardIcon(String type) {
    if (type.toLowerCase().contains('visa')) {
      return FontAwesomeIcons.ccVisa;
    } else if (type.toLowerCase().contains('mastercard')) {
      return FontAwesomeIcons.ccMastercard;
    } else if (type.toLowerCase().contains('paypal')) {
      return FontAwesomeIcons.paypal;
    }
    return Icons.credit_card;
  }

  // --- Action Handlers ---

  // void _handleLogout() async {
  //   try {
  //     await _auth.signOut();
  //     // Navigate back to the main, logged-out screen
  //     if (!mounted) return;
  //     // Assuming 'MainScreen' is your main entry point after logout
  //     Navigator.of(context).pushAndRemoveUntil(
  //       MaterialPageRoute(builder: (context) => const MainScreen()),
  //       (Route<dynamic> route) => false,
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Error during logout: $e')));
  //   }
  // }

  void _showAddPaymentDialog() {
    // Assuming you have this dialog imported and ready
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const AddPaymentCardDialog();
      },
    );
  }

  void _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  // --- Main Build Method ---

  @override
  Widget build(BuildContext context) {
    // Check if the screen width is less than a certain value for mobile layout
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _primaryBrandColor,
        iconTheme: const IconThemeData(color: Colors.white),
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
