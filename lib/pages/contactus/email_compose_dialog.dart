import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // For mailto:

class EmailComposeDialog extends StatefulWidget {
  final String recipientEmail; // The email address to send to

  const EmailComposeDialog({super.key, required this.recipientEmail});

  @override
  State<EmailComposeDialog> createState() => _EmailComposeDialogState();
}

class _EmailComposeDialogState extends State<EmailComposeDialog> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> sendEmailForContactus({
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

  Future<void> _sendEmail() async {
    final String subject = _subjectController.text;
    final String body = _bodyController.text;

    // Encode subject and body to handle special characters correctly
    final String encodedSubject = Uri.encodeComponent(subject);
    final String encodedBody = Uri.encodeComponent(body);

    final Uri emailLaunchUri = Uri.parse(
      'mailto:${widget.recipientEmail}?subject=$encodedSubject&body=$encodedBody',
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      // Show an error if no email client is available
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not open email client. Please ensure one is installed.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Compose Email'),
      content: SingleChildScrollView(
        // Use SingleChildScrollView for potential overflow
        child: Column(
          mainAxisSize: MainAxisSize.min, // Make the column take minimum space
          children: [
            // Recipient display (not editable in this simple form)
            Text(
              'To: ${widget.recipientEmail}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(
                labelText: 'Message',
                alignLabelWithHint: true, // Aligns label to top for multiline
                border: OutlineInputBorder(),
              ),
              maxLines: 5, // Allow multiple lines for the message body
              keyboardType: TextInputType.multiline,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close the dialog
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            // _sendEmail();
            sendEmailForContactus(
              recipientEmail: 'support@hidaayat.com',
              subject: _subjectController.text,
              textBody: "textBody",
            );
            Navigator.of(
              context,
            ).pop(); // Close the dialog after attempting to send
          },
          child: const Text('Send'),
        ),
      ],
    );
  }
}
