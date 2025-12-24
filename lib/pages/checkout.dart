// lib/checkout.dart

import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:hidaayat/services/auth.dart';
import 'package:hidaayat/styles/textstyle.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web/web.dart' as web;
import 'package:js/js.dart';
// --- ADD THESE IMPORTS ---
import 'package:http/http.dart' as http;
// -------------------------

import '../services/auth_provider.dart';
import '../widgets/login_popup_screen.dart';
import 'cart_provider.dart';

@JS()
external void launchMpgsCheckout(String sessionId, String orderId);

class CheckoutDialog extends StatefulWidget {
  const CheckoutDialog({super.key});

  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  // REMOVED: final double totalPrice = 20.00; (We use the cart total)
  bool _isProcessingPayment = false;

  void _showLoginRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Login Required'),
          content: const Text(
            'You must be logged in to proceed with payment. Please log in or register an account.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(ctx).pop(); // Close the alert
              },
            ),
            ElevatedButton(
              child: const Text('Login / Register'),
              onPressed: () {
                // 1. Close the alert dialog
                Navigator.of(ctx).pop();

                // 2. Close the main Checkout Dialog
                Navigator.of(context).pop();

                // 3. Open the LoginPopupScreen as a new dialog
                showDialog(
                  context: context,
                  builder: (BuildContext loginContext) {
                    return const LoginPopupScreen(); // This will show your custom login screen
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _launchMpgsCheckoutNew(double amount) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    print("AMOUNT ::: ${amount.toStringAsFixed(2)}");
    if (_isProcessingPayment) return;

    // (Authentication Check remains the same)
    final AuthServicesFire auth = AuthServicesFire();
    final authprovider = Provider.of<AuthProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final user = authprovider.currentUser; // authProvider.currentUser;
    if (!auth.isLogged()) {
      _showLoginRequiredDialog(context);
      return;
    }

    setState(() {
      _isProcessingPayment = true;
    });

    final secureBackendUrl = Uri.parse(
      'https://creatempgssession-vo3wh4gjaq-uc.a.run.app',
    );

    final baseUrl = web.window.location.href;

    print("BASE URL :::");
    print(baseUrl);

    final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString()}';
    final currency = 'USD';
    final userId = pref.getString('uid').toString(); //user?.uid.toString();

    print("UID :: $userId");
    if (userId.isEmpty) {
      _showErrorDialog('Payment server error: [User ID] not found!');
      return;
    }

    // 🎯 NEW: Prepare the cart items data structure
    final itemsData =
        cartProvider.items
            .map(
              (item) => {
                'name': item.package,
                'price': item.value,
                'quantity': item.qty,
                'currency': item.currency,
                'pkid': item.pkg_id,
                'stotal': item.totalValue,
              },
            )
            .toList();
    // Provider.of<CartProvider>(context, listen: false).currencyType;
    setState(() {
      _isProcessingPayment = true;
    });
    try {
      print("currency :: $currency");
      print(secureBackendUrl);

      final response = await http.post(
        secureBackendUrl,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': amount.toStringAsFixed(2),
          'currency': currency,
          'orderId': orderId,
          'baseurl': baseUrl,
          'userId': userId,
          'items': itemsData,
        }),
      );

      print("response.statusCode ::${response.statusCode}");
      print("response.statusCode ::${response.body}");
      if (response.statusCode == 200) {
        await pref.setString('last_checkout_order_id', orderId);
        final body = json.decode(response.body);

        final sessionId = body['session']['id'];

        print("MPGS Checkout launch requested for Session: $sessionId");

        if (sessionId != null) {
          Future.microtask(() {
            launchMpgsCheckout(sessionId, orderId);
          });
        } else {
          _showErrorDialog(
            'Payment setup failed. Missing session ID from backend.',
          );
        }
      } else {
        final errorBody = json.decode(response.body);
        _showErrorDialog(
          'Payment server error: ${errorBody['details'] ?? 'Please contact support.'}',
        );
      }
    } catch (e) {
      print(e);
      _showErrorDialog(
        'An error occurred during session creation: ${e.toString()}',
      );
    }

    setState(() {
      _isProcessingPayment = false;
    });
  }

  void _launchMpgsCheckoutNewOLD(double amount) async {
    if (_isProcessingPayment) return;

    // 🎯 STEP 1: Get the Auth Provider
    //final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final AuthServicesFire auth = AuthServicesFire();
    // 🎯 STEP 2: CHECK AUTHENTICATION STATUS
    if (!auth.isLogged()) {
      // If user is NOT logged in, show the login prompt and STOP
      _showLoginRequiredDialog(context);
      return;
    }

    // If the user IS logged in, proceed with payment logic

    setState(() {
      _isProcessingPayment = true;
    });

    // 1. THIS IS THE URL TO YOUR SECURE BACKEND.
    final backendUrl = Uri.parse('https://echotest-vo3wh4gjaq-uc.a.run.app');
    final currency =
        Provider.of<CartProvider>(context, listen: false).currencyType;

    try {
      // 2. Call your backend with the amount and currency
      final response = await http.post(
        backendUrl,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': amount.toStringAsFixed(2),
          'currency': currency,
        }),
      );

      print(response.body);
      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        // 3. Get the redirect URL from YOUR backend's response
        final redirectUrl = body['redirectUrl'];

        if (redirectUrl != null) {
          // 4. Redirect the user to the MPGS payment page
          // Use '_self' to redirect in the same tab for a better UX
          web.window.open(redirectUrl, '_self');
        } else {
          _showErrorDialog('Failed to get payment URL. Please try again.');
        }
      } else {
        // Handle errors from your backend
        _showErrorDialog('Payment server error. Please contact support.');
      }
    } catch (e) {
      // Handle network or other errors
      _showErrorDialog('An error occurred: ${e.toString()}');
    }

    setState(() {
      _isProcessingPayment = false;
    });
  }

  // --- EXISTING STRIPE FUNCTION ---
  void _launchStripeCheckout(double amount) {
    // ... (your existing function)
    final stripeUrl = Uri.parse(
      'https://checkout.stripe.com/pay/cs_test_YOUR_CHECKOUT_SESSION_ID',
    );
    web.window.open(stripeUrl.toString(), '_blank');
  }

  // --- EXISTING PAYPAL FUNCTIONS ---
  void _showPayPalButton(double amount) {
    // ... (your existing function)
    // ...
  }

  void _renderPayPalButton(double amount) {
    // ... (your existing function)
    // ...
  }

  // ---
  // --- NEW MPGS/COMMERCIAL BANK FUNCTION ---
  // ---
  void _launchMpgsCheckoutOld(double amount) async {
    setState(() {
      _isProcessingPayment = true;
    });

    // 1. THIS IS THE URL TO YOUR SECURE BACKEND.
    // You must create this endpoint.
    final backendUrl = Uri.parse('https://cbcmpgs.gateway.mastercard.com/');
    final currency =
        Provider.of<CartProvider>(context, listen: false).currencyType;

    try {
      // 2. Call your backend with the amount and currency
      final response = await http.post(
        backendUrl,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'amount': amount.toStringAsFixed(2),
          'currency': currency,
        }),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        // 3. Get the redirect URL from YOUR backend's response
        final redirectUrl = body['redirectUrl'];

        if (redirectUrl != null) {
          // 4. Redirect the user to the MPGS payment page
          // Use '_self' to redirect in the same tab for a better UX
          web.window.open(redirectUrl, '_self');
        } else {
          _showErrorDialog('Failed to get payment URL. Please try again.');
        }
      } else {
        // Handle errors from your backend
        _showErrorDialog('Payment server error. Please contact support.');
      }
    } catch (e) {
      // Handle network or other errors
      _showErrorDialog('An error occurred: ${e.toString()}');
    }

    setState(() {
      _isProcessingPayment = false;
    });
  }

  // Helper function to show errors
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Payment Error'),
            content: Text(message),
            actions: [
              TextButton(
                child: Text('Okay'),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
    );
  }

  @override
  void initState() {
    super.initState();
    // We get the total from the provider, so we can't pass it here.
    // We'll pass it when the button is clicked.

    // 庁 FIX: Read total from provider for PayPal button setup
    // Use addPostFrameCallback to ensure provider is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final cart = Provider.of<CartProvider>(context, listen: false);
        _showPayPalButton(cart.totalAmount);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final double cartTotal = cart.totalAmount;
    final String currency = cart.currencyType;

    // --- Invoice Data Table Setup ---
    final List<DataRow> itemRows =
        cart.items.map((item) {
          return DataRow(
            cells: [
              DataCell(
                Text(item.package, style: const TextStyle(fontSize: 12)),
              ),
              DataCell(
                Text(
                  item.qty.toStringAsFixed(0),
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
              DataCell(
                Text(
                  '$currency ${item.value.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.right,
                ),
              ),
              DataCell(
                Text(
                  '$currency ${item.totalValue.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          );
        }).toList();
    // ---------------------------------

    return _isProcessingPayment
        ? const Center(
          child: CircularProgressIndicator(), // Show loading spinner
        )
        : SingleChildScrollView(
          padding: EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Order Summary", // Changed from Checkout Summary
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              // const SizedBox(height: 16),

              // --- Data Table (Invoice Item List) ---
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxHeight: 400,
                ), // Max height for scrollable items
                child: SingleChildScrollView(
                  child: DataTable(
                    columnSpacing: 12,
                    horizontalMargin: 0,
                    // dataRowMaxHeight: 30, // Make rows compact
                    columns: const [
                      DataColumn(
                        label: Text(
                          'Package',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Qty',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: SizedBox(
                          width: 100,
                          child: Text(
                            textAlign: TextAlign.end,
                            'Unit Price',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        numeric: true,
                      ),
                      DataColumn(
                        label: SizedBox(
                          width: 100,
                          child: Text(
                            'Total',
                            textAlign: TextAlign.end,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        numeric: true,
                      ),
                    ],
                    rows: itemRows,
                  ),
                ),
              ),

              const Divider(height: 24, color: Colors.grey),

              // --- Totals Block ---
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // You can add subtotal/tax rows here if needed
                      Text(
                        "ORDER TOTAL",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        '$currency ${cartTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24, // Larger for emphasis
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(
                            255,
                            24,
                            120,
                            115,
                          ), // Use your primary color
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              const Center(
                child: Text(
                  "Select your payment method:",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),

              const SizedBox(height: 16),

              // --- Payment Buttons ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _launchMpgsCheckoutNew(cartTotal),
                    icon: Image.asset('assets/images/combank.png', height: 20),
                    // icon: Icon(
                    //   Icons.account_balance,
                    //   color: Colors.blue.shade100,
                    // ),
                    label: Text(
                      "Pay with ComBank",
                      style: textStyle(fontColor: Colors.blue.shade100),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                    ),
                  ),
                  // ElevatedButton.icon(
                  //   onPressed: () => _launchStripeCheckout(cartTotal),
                  //   icon: Icon(
                  //     Icons.credit_card,
                  //     color: Colors.deepPurple.shade100,
                  //   ),
                  //   label: Text(
                  //     "Pay with Stripe",
                  //     style: textStyle(fontColor: Colors.deepPurple.shade100),
                  //   ),
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.deepPurple,
                  //   ),
                  // ),
                ],
              ),

              const SizedBox(height: 16),
              // Center(
              //   child: Text(
              //     "Or pay via PayPal:",
              //     style: TextStyle(fontSize: 16),
              //   ),
              // ),
              SizedBox(
                key: UniqueKey(),
                height: 60,
                // Your PayPal button is rendered here
                child: const HtmlElementView(
                  viewType: 'paypal-button-container',
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
  }
  // @override
  // Widget build(BuildContext context) {
  //   final cart = Provider.of<CartProvider>(context);
  //   final double cartTotal = cart.totalAmount;
  //   final String currency = cart.currencyType;

  //   return _isProcessingPayment
  //       ? Center(
  //         child: CircularProgressIndicator(), // Show loading spinner
  //       )
  //       : Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Text(
  //                 "Checkout Summary",
  //                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
  //               ),
  //               IconButton(
  //                 icon: Icon(Icons.close, color: Colors.red),
  //                 onPressed: () => Navigator.of(context).pop(),
  //               ),
  //             ],
  //           ),
  //           SizedBox(height: 16),
  //           Text(
  //             "Total: $currency ${cartTotal.toStringAsFixed(2)}",
  //             style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //           ),

  //           // This part should probably be dynamic from the cart items,
  //           // but for now, I'll leave your hardcoded text.
  //           // Text(
  //           //   "/\$ 330ML x40: \$20.00",
  //           // ), // <-- This seems like old static text
  //           // ⬇️ ADD THIS DYNAMIC LIST ⬇️
  //           ListView.builder(
  //             shrinkWrap: true, //
  //             physics:
  //                 NeverScrollableScrollPhysics(), // Disables scrolling inside the dialog
  //             itemCount: cart.items.length,
  //             itemBuilder: (ctx, i) {
  //               final item = cart.items[i];
  //               return ListTile(
  //                 dense: true,
  //                 contentPadding: EdgeInsets.symmetric(
  //                   vertical: 0,
  //                   horizontal: 4,
  //                 ),
  //                 title: Text(
  //                   item.package, // The full description
  //                   style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
  //                 ),
  //                 subtitle: Text(
  //                   'Qty: ${item.qty.toStringAsFixed(0)} @ $currency ${item.value.toStringAsFixed(2)}',
  //                   style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
  //                 ),
  //                 trailing: Text(
  //                   '$currency ${item.totalValue.toStringAsFixed(2)}',
  //                   style: TextStyle(
  //                     fontSize: 12,
  //                     fontWeight: FontWeight.bold,
  //                     color: Colors.black87,
  //                   ),
  //                 ),
  //               );
  //             },
  //           ),
  //           Divider(height: 24, color: Colors.grey.shade400),

  //           // --- REMOVED THE DUPLICATE BUTTONS AND TOTAL ---
  //           SizedBox(height: 24),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //             children: [
  //               // --- NEW BUTTON FOR COMMERCIAL BANK (MPGS) ---
  //               ElevatedButton.icon(
  //                 onPressed: () => _launchMpgsCheckout(cartTotal),
  //                 icon: Icon(
  //                   Icons.account_balance,
  //                   color: Colors.blue.shade100,
  //                 ),
  //                 label: Text(
  //                   "Pay with ComBank",
  //                   style: textStyle(fontColor: Colors.blue.shade100),
  //                 ),
  //                 style: ElevatedButton.styleFrom(
  //                   backgroundColor: Colors.blue.shade800,
  //                 ),
  //               ),

  //               // ElevatedButton.icon(
  //               //   onPressed: () => _launchStripeCheckout(cartTotal),
  //               //   icon: Icon(
  //               //     Icons.credit_card,
  //               //     color: Colors.deepPurple.shade100,
  //               //   ),
  //               //   label: Text(
  //               //     "Pay with Stripe",
  //               //     style: textStyle(fontColor: Colors.deepPurple.shade100),
  //               //   ),
  //               //   style: ElevatedButton.styleFrom(
  //               //     backgroundColor: Colors.deepPurple,
  //               //   ),
  //               // ),
  //             ],
  //           ),
  //           SizedBox(height: 16),
  //           Center(
  //             child: Text("Or pay via PayPal:", style: TextStyle(fontSize: 16)),
  //           ),
  //           Container(
  //             key: UniqueKey(),
  //             height: 60,
  //             // Your PayPal button is rendered here
  //             child: HtmlElementView(viewType: 'paypal-button-container'),
  //           ),

  //           // --- HIDE THE EXTRA PAYPAL BUTTON ---
  //           // ElevatedButton.icon(
  //           //   onPressed: () => _showPayPalButton(cartTotal), // Pass cartTotal
  //           //   icon: Icon(Icons.paypal, color: Colors.blue.shade100),
  //           //   label: Text(
  //           //     "Pay with PayPal",
  //           //     style: textStyle(fontColor: Colors.blue.shade100),
  //           //   ),
  //           //   style: ElevatedButton.styleFrom(
  //           //     backgroundColor: Colors.blue.shade800,
  //           //   ),
  //           // ),
  //           SizedBox(height: 16),
  //         ],
  //       );
  // }
}
