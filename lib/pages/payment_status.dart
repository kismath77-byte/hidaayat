// lib/payment_status.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Needed for context.go()
import 'dart:html' as html;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // Keep if you need to call a status API later

class PaymentStatusPage extends StatefulWidget {
  const PaymentStatusPage({super.key});

  @override
  State<PaymentStatusPage> createState() => _PaymentStatusPageState();
}

class _PaymentStatusPageState extends State<PaymentStatusPage> {
  String _statusMessage = 'Checking payment status...';
  bool _isSuccess = false;
  bool _isLoading = true; // Start as loading while checking URL

  @override
  void initState() {
    super.initState();
    // Check URL parameters immediately on load
    _checkInitialUrlStatus();
  }

  void _checkInitialUrlStatus() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    final uri = Uri.parse(html.window.location.href);
    final status = uri.queryParameters['status'];
    final orderId = pref.getString(
      'last_checkout_order_id',
    ); //uri.queryParameters['orderId']; // MPGS might return this

    if (status != null) {
      if (status == 'success') {
        _isSuccess = true;
        _statusMessage = 'Payment Successful!';
      } else if (status == 'cancel') {
        _isSuccess = false;
        _statusMessage = 'Payment Cancelled.';
      } else {
        _isSuccess = false;
        _statusMessage = 'Payment Failed or Error Occurred.';
      }

      // Optionally, show the order ID
      if (orderId != null) {
        _statusMessage += '\nOrder Reference: $orderId';
      }

      // Clean the URL (remove status query parameters)
      // This helps prevent re-processing the URL on soft navigation
      html.window.history.pushState(null, 'Payment Status', uri.path);

      final userId = pref.getString('uid').toString(); //user?.uid.toString();
      final userEmail =
          pref.getString('email').toString(); //user?.uid.toString();

      print("UID :: $userId");
      print("user Email  :: $userEmail");
      print("status ::: $_statusMessage");
      if (userId.isEmpty) {
        _showErrorDialog('Payment server error: [User ID] not found!');
        return;
      }

      await FirebaseFirestore.instance
          .collection('transactions')
          .doc(orderId)
          .update({'paymentStatus': "SUCCESS"});
      // Simulate a brief delay before displaying the result
      await sendEmailForSuccessPaid(
        recipientEmail: pref.getString('email').toString(),
        subject: "Your payment was successful - HIDAAYAT",
        textBody: "Your payment has been received successfully.",
      );
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      });
    } else {
      // If no status is in the URL, this page was navigated to directly
      setState(() {
        _statusMessage = 'No payment status found in URL.';
        _isLoading = false;
      });
    }
  }

  Future<void> sendEmailForSuccessPaid({
    required String recipientEmail,
    required String subject,
    required String textBody,
  }) async {
    try {
      // 1. Access the instance using the class defined by the import
      final functions = FirebaseFunctions.instance; // Now defined!

      // 1. Define the full HTML template as a single string variable
      const String emailHtmlTemplate = """
<div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 20px; border: 1px solid #ddd; text-align: center; color: #333;">

    <p style="font-size: 24px; direction: rtl; text-align: center; margin-bottom: 20px;">
        جَزَاكَ اللَّهُ خَيْرًا
    </p>

    <p style="font-size: 16px; line-height: 1.5; margin-bottom: 15px;">
        "Your payment has been received, and your gift is now being prepared for distribution"
    </p>
    <p style="font-size: 16px; line-height: 1.5; margin-bottom: 15px;">
        We will notify you once it reaches those in need.
    </p>
    <p style="font-size: 16px; line-height: 1.5; margin-bottom: 30px; font-weight: bold;">
        May Allah bless you and increase your goodness.
    </p>

    <p style="font-size: 18px; direction: rtl; text-align: center; margin-bottom: 20px; color: #004d99; font-weight: bold;">
        بَارَكَ اللَّهُ فِيكَ
    </p>
    
    <a href="https://www.hidaayat.com" style="color: #004d99; text-decoration: none; font-weight: bold; font-size: 16px; display: block; margin-bottom: 5px;">
        www.hidaayat.com
    </a>
    <a href="mailto:support@hidaayat.com" style="color: #004d99; text-decoration: none; font-weight: bold; font-size: 16px; display: block; margin-bottom: 40px;">
        support@hidaayat.com
    </a>
    
    <div style="border-top: 1px solid #eee; padding-top: 20px;">
        <p style="font-size: 14px; margin-bottom: 10px;">
            Share with someone close to you and multiply your reward together, In shaa Allah.
        </p>
        
        <p style="font-size: 14px; font-style: italic; margin-bottom: 5px;">
            The Prophet Muhammad ﷺ said:
        </p>
        <p style="font-size: 16px; font-weight: bold; color: #007bff; margin-bottom: 5px;">
            "Whoever guides someone to goodness will have a reward like the one who did it."
        </p>
        <p style="font-size: 12px; margin-bottom: 20px;">
            Sahih Muslim (Hadith 1893)
        </p>

        <p style="font-size: 18px; direction: rtl; text-align: center; margin-bottom: 20px; line-height: 1.8;">
            مَنْ دَلَّ عَلَى خَيْرٍ فَلَهُ مِثْلُ أَجْرِ فَاعِلِهِ
        </p>
        
        <a href="#" style="display: inline-block; background-color: #007bff; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; font-weight: bold;">
            Share
        </a>
    </div>

</div>
""";

      final Map<String, dynamic> dataToSend = {
        'to': recipientEmail,
        'subject': subject,
        'message': emailHtmlTemplate,
      };

      // print(dataToSend);
      // 2. Call the function using its short name (from the codebase 'email_services')
      final HttpsCallable callable = functions.httpsCallable('sendServerEmail');

      await callable.call(dataToSend);

      print('Email sent successfully!');
    } on FirebaseFunctionsException catch (e) {
      print('Functions Error: ${e.code} - ${e.message}');
    } catch (e) {
      print('An unknown error occurred: $e');
    }
  }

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
  // Removed the unnecessary _checkPaymentStatus() function

  @override
  Widget build(BuildContext context) {
    // Determine color and icon based on the status
    final Color color =
        _isSuccess ? Colors.green.shade700 : Colors.red.shade700;
    final IconData icon = _isSuccess ? Icons.check_circle : Icons.cancel;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Status')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child:
              _isLoading
                  ? const CircularProgressIndicator()
                  : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // 1. Icon (Large and Colored)
                      Icon(icon, size: 100, color: color),
                      const SizedBox(height: 30),

                      // 2. Status Message
                      Text(
                        _statusMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 50),

                      // 3. Back to Home Button
                      SizedBox(
                        width: 250, // Fixed width for the button
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Navigate back to the home route
                            context.go('/');
                          },
                          icon: const Icon(Icons.home),
                          label: const Text('Back to Home'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.teal, // Use your primary color
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            textStyle: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }
}
