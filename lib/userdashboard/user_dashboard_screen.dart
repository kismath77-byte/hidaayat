import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; // For kDebugMode
import 'package:intl/intl.dart'; // For date formatting

// Assuming these imports exist from previous steps
import 'package:hidaayat/pages/cardstore/add_payment_card_dialog.dart';
import '../l10n/app_localizations.dart';
import '../locale_provider.dart';
import '../main.dart';
import 'edit_profile_dialog.dart';
import 'transaction_history.dart';

// --- Dummy Data Models (Keep these separate for now) ---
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
  final String link;

  Invoice({
    required this.id,
    required this.totalAmount,
    required this.date,
    required this.status,
    required this.link,
  });
}

class PaymentMethod {
  final String type;
  final String lastFourDigits;
  final String expiryDate;
  final String cardHolderName;

  PaymentMethod({
    required this.type,
    required this.lastFourDigits,
    required this.expiryDate,
    required this.cardHolderName,
  });
}
// --- End Dummy Data Models ---

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({Key? key}) : super(key: key);

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  UserProfileModel? _userProfile;
  bool _isFetching = true, loadTrans = true;

  static const Color _primaryBrandColor = Color.fromARGB(255, 24, 120, 115);
  final GlobalKey _secKeyAboutus = GlobalKey();
  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
    _fetchTransaction();
  }

  List<Transaction> transactions = [];

  Future<void> _fetchTransaction() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Handle navigation to login or main screen if no user is found
      // setState(() {
      //   _isFetchingTrns = false;
      // });
      return;
    }
    print("FDFDFD ::: ${user.uid}");

    var qsTrans =
        await FirebaseFirestore.instance
            .collection('transactions')
            .where('userId', isEqualTo: user.uid)
            // .doc(user.uid)
            .get();

    if (qsTrans.docs.isNotEmpty) {
      List<Transaction> trmpTrans = [];
      for (var dsTrans in qsTrans.docs) {
        var lstLis = dsTrans.get('items') as List<dynamic>;
        String des = "";
        double gTotal = 0.0;
        // var curDate = Timestamp.fromDate(dsTrans.get('creationTime')).toDate();
        final timestamp = dsTrans.get('creationTime') as Timestamp;
        var curDate = timestamp.toDate();
        for (var l in lstLis) {
          des = des.isEmpty ? l['name'] : "$des %${l['name']}";
          gTotal += l['stotal'];
        }
        trmpTrans.add(
          Transaction(
            id: dsTrans.get('orderId').toString(),
            description: des,
            amount: gTotal,
            date: curDate,
            status: dsTrans.get("paymentStatus"),
          ),
        );
      } // TRN LOOP END
      setState(() {
        loadTrans = false;
        transactions.addAll(trmpTrans);
      });
    }
  }

  // --- Data Fetching ---
  Future<void> _fetchUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Handle navigation to login or main screen if no user is found
      setState(() {
        _isFetching = false;
      });
      return;
    }

    try {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);
      final docSnapshot = await docRef.get();
      final data = docSnapshot.data();

      setState(() {
        _userProfile = UserProfileModel.fromFirestore(user, data);
        _isFetching = false;
        print("photoURL XXX :: ${_userProfile?.photoURL}");
      });
    } catch (e) {
      print('Error fetching user profile: $e');
      // Fallback to minimal profile if Firestore fails
      setState(() {
        _userProfile = UserProfileModel.fromFirestore(user, null);
        _isFetching = false;
      });
    }
  }

  // --- Profile Editing and Logout ---
  void _showEditProfileDialog() {
    if (_userProfile == null) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return EditProfileDialog(
          userProfile: _userProfile!,
          onProfileUpdated: (updatedProfile) {
            setState(() {
              _userProfile = updatedProfile;
            });
            // Dismiss the dialog
            // Navigator.of(context).pop();
          },
        );
      },
    );
  }

  // --- Utility Widgets ---
  Widget _buildSectionCard({required String title, required Widget content}) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _primaryBrandColor.darken(10),
              ),
            ),
            const Divider(height: 20, thickness: 1),
            content,
          ],
        ),
      ),
    );
  }

  // --- Profile Details Section ---
  Widget _buildProfileDetails() {
    print("photoURL :: ${_userProfile?.photoURL}");
    if (_isFetching) {
      return _buildSectionCard(
        title: 'Profile Details',
        content: const Center(child: CircularProgressIndicator()),
      );
    }

    return _buildSectionCard(
      title: 'Profile Details',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Profile Picture Placeholder/Display
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.grey.shade200,
                backgroundImage:
                    _userProfile!.photoURL.isNotEmpty
                        ? NetworkImage(_userProfile!.photoURL)
                        : null,
                child:
                    _userProfile!.photoURL.isEmpty
                        ? Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.grey.shade600,
                        )
                        : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userProfile!.displayName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _userProfile!.email,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Mobile:', _userProfile!.mobileNumber, Icons.phone),
          _buildInfoRow('Address:', _userProfile!.address, Icons.location_on),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                onPressed: _showEditProfileDialog,
                icon: const Icon(Icons.edit, size: 15),
                label: const Text(
                  'Edit Profile',
                  style: TextStyle(fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBrandColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: null,
                icon: const Icon(Icons.exit_to_app, color: Colors.red),
                label: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 15, color: _primaryBrandColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Dummy Sections (for completeness) ---

  Widget _buildTransactionDetails() {
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    print("currentUserId  :: $currentUserId");
    if (currentUserId == null) {
      return const Center(child: Text("Error: User not logged in."));
    }

    // return Card(
    //   margin: const EdgeInsets.symmetric(vertical: 8),
    //   elevation: 3,
    //   child: Padding(
    //     padding: const EdgeInsets.all(16.0),
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         Text(
    //           'Transaction History'.toUpperCase(),
    //           style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    //         ),
    //         const Divider(),
    //         // 🎯 Call the new widget to fetch and display data
    //         TransactionHistoryList(userId: currentUserId!),
    //       ],
    //     ),
    //   ),
    // );
    // transactions = [
    //   Transaction(
    //     id: 'T-1001',
    //     description: 'Car Passport Registration',
    //     amount: 59.99,
    //     date: DateTime(2025, 10, 20),
    //     status: 'SUCCESS',
    //   ),
    //   Transaction(
    //     id: 'T-1002',
    //     description: 'Maintenance Record Subscription',
    //     amount: 9.99,
    //     date: DateTime(2025, 11, 1),
    //     status: 'Pending',
    //   ),
    //   Transaction(
    //     id: 'T-1002',
    //     description: 'Maintenance Record Subscription',
    //     amount: 9.99,
    //     date: DateTime(2025, 11, 1),
    //     status: 'Pending',
    //   ),
    //   Transaction(
    //     id: 'T-1002',
    //     description: 'Maintenance Record Subscription',
    //     amount: 9.99,
    //     date: DateTime(2025, 11, 1),
    //     status: 'Pending',
    //   ),
    // ];

    print("RECENT REANSACTION");
    return loadTrans
        ? Center(child: CupertinoActivityIndicator())
        : _buildSectionCard(
          title: 'Recent Transactions',
          content: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: transactions.length,
            separatorBuilder:
                (context, index) => const Divider(
                  height:
                      1, // Controls the total space allocated to the separator
                  thickness: 1, // Controls the visual thickness of the line
                  indent: 16, // Left padding
                  endIndent: 16, // Right padding
                ),
            itemBuilder: (context, index) {
              final tx = transactions[index];
              List<String> lstDes = tx.description.split(" %");
              return ListTile(
                leading: Icon(
                  tx.status == 'SUCCESS'
                      ? Icons.check_circle
                      : Icons.hourglass_empty,
                  color: tx.status == 'SUCCESS' ? Colors.green : Colors.orange,
                ),
                title: Column(
                  children: List.generate(
                    lstDes.length,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child:
                          // Index is 0-based, so add 1 for display
                          lstDes[i].toString().trim() == " &"
                              ? SizedBox()
                              : Text(
                                '${lstDes[i]}.',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  ),
                ),
                // title: Text(
                //   tx.description,
                //   style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                // ),
                subtitle: Text(
                  '${DateFormat.yMMMd().format(tx.date)} | ID: ${tx.id}',
                ),
                trailing: Text(
                  '\$${tx.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color:
                        tx.status == 'SUCCESS'
                            ? _primaryBrandColor
                            : Colors.red,
                  ),
                ),
                dense: true,
              );
            },
          ),
        );
  }

  Widget _buildInvoiceDetails() {
    final invoices = [
      Invoice(
        id: 'INV-456',
        totalAmount: 59.99,
        date: DateTime(2025, 10, 20),
        status: 'Paid',
        link: 'https://example.com/invoice/456',
      ),
      Invoice(
        id: 'INV-457',
        totalAmount: 9.99,
        date: DateTime(2025, 11, 1),
        status: 'Due',
        link: 'https://example.com/invoice/457',
      ),
    ];

    Future<void> _launchUrl(String url) async {
      final uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        // Handle error: Could not launch URL
        print('Could not launch $url');
      }
    }

    return _buildSectionCard(
      title: 'Invoices',
      content: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: invoices.length,
        itemBuilder: (context, index) {
          final inv = invoices[index];
          return ListTile(
            title: Text('Invoice ${inv.id}'),
            subtitle: Text(DateFormat.yMMMd().format(inv.date)),
            trailing: TextButton(
              onPressed: () => _launchUrl(inv.link),
              child: const Text('View PDF'),
            ),
            dense: true,
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethods() {
    final paymentMethods = [
      PaymentMethod(
        type: 'Visa',
        lastFourDigits: '1234',
        expiryDate: '12/26',
        cardHolderName: 'JOHN DOE',
      ),
      PaymentMethod(
        type: 'PayPal',
        lastFourDigits: '****',
        expiryDate: 'N/A',
        cardHolderName: 'JOHN.DOE@MAIL.COM',
      ),
    ];

    return _buildSectionCard(
      title: 'Payment Methods',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: paymentMethods.length,
            itemBuilder: (context, index) {
              final pm = paymentMethods[index];
              return ListTile(
                leading: Icon(
                  pm.type == 'PayPal'
                      ? FontAwesomeIcons.paypal
                      : FontAwesomeIcons.solidCreditCard,
                  color: _primaryBrandColor,
                ),
                title: Text('${pm.type} ending in ${pm.lastFourDigits}'),
                subtitle: Text('Expires: ${pm.expiryDate}'),
                trailing:
                    pm.type == 'Visa'
                        ? const Text(
                          'Default',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                        : null,
                dense: true,
              );
            },
          ),
          const Divider(),
          Center(
            child: TextButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddPaymentCardDialog(),
                );
              },
              icon: const Icon(Icons.add, color: _primaryBrandColor),
              label: const Text(
                'Add Payment Method',
                style: TextStyle(color: _primaryBrandColor),
              ),
            ),
          ),
        ],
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
    return _buildSectionCard(
      title: 'Language & Locale',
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

  // --- Main Build Method ---

  @override
  Widget build(BuildContext context) {
    // Check for mobile/desktop width
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: NavBar(_secKeyAboutus),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child:
            isMobile
                ? _buildMobileLayout() // Stacked layout for mobile
                : _buildDesktopLayout(), // Grid/column layout for desktop/wider screens
      ),
    );
  }

  // --- Responsive Layout Builders ---\
  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProfileDetails(), // Profile at the top
        // Row(children: [_buildTransactionDetails(), _buildLanguageSetting()]),
        // _buildInvoiceDetails(),

        // _buildPaymentMethods(),
        _buildTransactionDetails(), _buildLanguageSetting(),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Profile Details takes full width
        Row(children: [Expanded(child: _buildProfileDetails())]),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildTransactionDetails()),
            const SizedBox(width: 16),
            Expanded(child: _buildLanguageSetting()), //_buildInvoiceDetails()),
          ],
        ),
        // Row(
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   children: [
        //     Expanded(child: _buildLanguageSetting()),
        //     const SizedBox(width: 16),
        //     // Expanded(child: _buildPaymentMethods()),
        //   ],
        // ),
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
