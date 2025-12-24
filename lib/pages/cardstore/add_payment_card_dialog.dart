import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// --- Utility Classes for Card Formatting and Validation ---

class CardUtils {
  // Helper to determine card type based on number (simplified)
  static IconData getCardIcon(String? cardNumber) {
    if (cardNumber == null || cardNumber.isEmpty) {
      return FontAwesomeIcons.creditCard;
    }
    // Basic check for Visa (4), Mastercard (5)
    if (cardNumber.startsWith('4')) {
      return FontAwesomeIcons.ccVisa;
    } else if (cardNumber.startsWith('5')) {
      return FontAwesomeIcons.ccMastercard;
    }
    return FontAwesomeIcons.creditCard;
  }

  // Simplified Card Number validation (only checks length)
  static String? validateCardNum(String? value) {
    if (value == null || value.isEmpty) {
      return 'Card number is required.';
    }
    if (value.replaceAll(' ', '').length < 15) {
      return 'Enter a valid card number (15-16 digits).';
    }
    return null;
  }

  // Simplified Expiry Date validation (MM/YY)
  static String? validateDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Expiry date is required.';
    }
    final List<String> parts = value.split('/');
    if (parts.length != 2) return 'Format must be MM/YY.';

    try {
      final int month = int.parse(parts[0]);
      final int year = int.parse(parts[1]);

      if (month < 1 || month > 12) return 'Invalid month.';

      final now = DateTime.now();
      final currentYear = now.year % 100;

      if (year < currentYear) return 'Card has expired.';
      if (year == currentYear && month < now.month) return 'Card has expired.';

      return null;
    } catch (e) {
      return 'Invalid date format.';
    }
  }

  // Card Number formatter for display
  static String formatCardNumber(String number) {
    String cleanNumber = number.replaceAll(' ', '');
    String result = '';
    for (int i = 0; i < cleanNumber.length; i++) {
      result += cleanNumber[i];
      if ((i + 1) % 4 == 0 && i != cleanNumber.length - 1) {
        result += ' ';
      }
    }
    return result;
  }
}

// --- Payment Card Model for Firestore ---
// This model holds the SECURE token and DISPLAY-ONLY data
class SavedPaymentMethod {
  final String id;
  final String token; // Secure token from PSP (Simulated here)
  final String type;
  final String lastFourDigits;
  final String expiryMonth;
  final String expiryYear;
  final String cardHolderName;

  SavedPaymentMethod({
    required this.id,
    required this.token,
    required this.type,
    required this.lastFourDigits,
    required this.expiryMonth,
    required this.expiryYear,
    required this.cardHolderName,
  });

  // Constructor to create a model from Firestore data
  factory SavedPaymentMethod.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SavedPaymentMethod(
      id: doc.id,
      token: data['token'] ?? '',
      type: data['type'] ?? 'Card',
      lastFourDigits: data['lastFourDigits'] ?? '****',
      expiryMonth: data['expiryMonth'] ?? 'MM',
      expiryYear: data['expiryYear'] ?? 'YY',
      cardHolderName: data['cardHolderName'] ?? 'N/A',
    );
  }

  // Method to convert the model to Firestore data map
  Map<String, dynamic> toFirestore() {
    return {
      'token': token,
      'type': type,
      'lastFourDigits': lastFourDigits,
      'expiryMonth': expiryMonth,
      'expiryYear': expiryYear,
      'cardHolderName': cardHolderName,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

// --- AddPaymentCardDialog Widget ---
class AddPaymentCardDialog extends StatefulWidget {
  const AddPaymentCardDialog({super.key});

  @override
  State<AddPaymentCardDialog> createState() => _AddPaymentCardDialogState();
}

class _AddPaymentCardDialogState extends State<AddPaymentCardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();

  String _currentCardNumber = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cardNumberController.addListener(_updateCardNumber);
  }

  @override
  void dispose() {
    _cardNumberController.removeListener(_updateCardNumber);
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _updateCardNumber() {
    // Used to instantly update the card icon based on the first few digits
    setState(() {
      _currentCardNumber = _cardNumberController.text;
    });
  }

  // This is where secure payment processing would happen in a real app.
  // For this example, we simulate the tokenization step.
  Future<void> _saveCardDetails() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // --- STEP 1: Process and Get Token (Simulated) ---
      // In a real app, this would be an API call to Stripe/PayPal SDK.
      final String fullCardNumber = _cardNumberController.text.replaceAll(
        ' ',
        '',
      );
      final String lastFourDigits = fullCardNumber.substring(
        fullCardNumber.length - 4,
      );
      final List<String> expiryParts = _expiryDateController.text.split('/');

      // Simulate getting a secure token from a PSP
      final String secureToken =
          'tok_' + DateTime.now().microsecondsSinceEpoch.toString();

      final newPaymentMethod = SavedPaymentMethod(
        id: '', // Firestore will assign the ID
        token: secureToken,
        type:
            fullCardNumber.startsWith('4')
                ? 'Visa'
                : (fullCardNumber.startsWith('5') ? 'MasterCard' : 'Card'),
        lastFourDigits: lastFourDigits,
        expiryMonth: expiryParts[0],
        expiryYear: expiryParts[1],
        cardHolderName: _cardHolderController.text,
      );

      // --- STEP 2: Save Token to Firestore ---
      try {
        final userId = FirebaseAuth.instance.currentUser?.uid;
        if (userId == null) {
          throw Exception("User is not authenticated. Cannot save card.");
        }

        // Firestore Path: /artifacts/{appId}/users/{userId}/payment_methods
        // Note: The __app_id variable is expected in the environment
        final appId = const String.fromEnvironment(
          'app_id',
          defaultValue: 'hidaayat',
        );
        final paymentCollectionPath =
            'artifacts/$appId/users/$userId/payment_methods';

        await FirebaseFirestore.instance
            .collection(paymentCollectionPath)
            .add(newPaymentMethod.toFirestore());

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment method added successfully!')),
          );
          Navigator.of(context).pop(true); // Pop and signal success
        }
      } catch (e) {
        print('Error saving payment method: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save card: ${e.toString()}')),
          );
          Navigator.of(context).pop(false); // Pop and signal failure
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Payment Method'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Card Number Field
              TextFormField(
                controller: _cardNumberController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Card Number',
                  hintText: 'xxxx xxxx xxxx xxxx',
                  prefixIcon: Icon(CardUtils.getCardIcon(_currentCardNumber)),
                ),
                maxLength: 19, // 16 digits + 3 spaces
                validator: CardUtils.validateCardNum,
              ),
              const SizedBox(height: 12),
              // Card Holder Name Field
              TextFormField(
                controller: _cardHolderController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Card Holder Name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator:
                    (value) =>
                        value == null || value.isEmpty
                            ? 'Name is required.'
                            : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  // Expiry Date Field
                  Expanded(
                    child: TextFormField(
                      controller: _expiryDateController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Expiry Date',
                        hintText: 'MM/YY',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      maxLength: 5, // MM/YY
                      validator: CardUtils.validateDate,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // CVV Field
                  Expanded(
                    child: TextFormField(
                      controller: _cvvController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'CVV',
                        hintText: '***',
                        prefixIcon: Icon(FontAwesomeIcons.lock),
                      ),
                      maxLength: 4,
                      validator:
                          (value) =>
                              value == null || value.length < 3
                                  ? 'Invalid CVV.'
                                  : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _saveCardDetails,
          icon:
              _isLoading
                  ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Icon(Icons.save),
          label: Text(_isLoading ? 'Saving...' : 'Save Card'),
        ),
      ],
    );
  }
}
