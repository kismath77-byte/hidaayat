import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import 'package:flutter/material.dart';
// Conditional import for the web platform
// If running on a non-web platform, this import will fail or be ignored,
// so we wrap the usage in conditional checks later.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../userdashboard/user_dashboard_screen.dart';
import 'login_popup_screen.dart';
import 'dart:io' show Platform; // For checking non-web platforms (Dart IO)
import 'package:flutter/foundation.dart'
    show kIsWeb; // For checking web platform

import 'package:url_launcher/url_launcher.dart';

// Note: If dart:html is imported in a project not targeting web, it can cause issues.
// We typically handle this using conditional imports, but for simplicity here,
// we'll rely on kIsWeb checks, assuming the environment allows this setup.
// For a production app, conditional imports are safer.
// import 'dart:html' if (dart.library.html) as html; // The safer way!

class RegisterPopupScreen extends StatefulWidget {
  const RegisterPopupScreen({Key? key}) : super(key: key);

  @override
  State<RegisterPopupScreen> createState() => _RegisterPopupScreenState();
}

class _RegisterPopupScreenState extends State<RegisterPopupScreen> {
  // ... (rest of your existing state and methods) ...

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Firestore Instance
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance; // <--- NEW: Firestore Instance

  static const Color _primaryBrandColor = Color.fromARGB(
    255,
    24,
    120,
    115,
  ); // Your brand color

  void _showSnackBar(String message, {Color backgroundColor = Colors.red}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: backgroundColor),
    );
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // final String userId = user.uid;
      // 1. 🔑 Firebase Authentication: Create User with Email and Password
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      final User? user = userCredential.user;

      if (user == null) {
        throw Exception("User creation failed.");
      }

      await sendEmailFromFlutter(
        recipientEmail: user.email.toString(),
        subject: "Welcome to - HIDAAYAT",
        textBody: "textBody",
      );

      final userId = user.uid;
      final fullName = _nameController.text.trim();

      // 2. 📝 Firebase Auth: Update Display Name (Saves Name to Auth Profile)
      await user.updateDisplayName(fullName);

      // 3. 💾 Firestore: Save Extended User Data to 'users' collection
      final userData = {
        'userId': userId,
        'name': fullName, // Save the manually entered name
        'email': user.email,
        'mobileNumber': '',
        'registrationMethod': 'Email/Password',
        'photoUrl': user.photoURL, // Will be null for manual registration
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
        'isProfileCompleted': false,
      };

      await _firestore
          .collection('users')
          .doc(userId)
          .set(userData, SetOptions(merge: true));

      // Success: Navigate to the dashboard or close the popup
      // Example: Navigator.of(context).pushReplacementNamed(UserDashboardScreen.routeName);

      // For this context, just print a message and close
      print('User registered and data saved successfully for UID: $userId');
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      // Handle Firebase Auth specific errors (e.g., 'email-already-in-use')
      String errorMessage;
      if (e.code == 'weak-password') {
        errorMessage = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'The account already exists for that email.';
      } else {
        errorMessage = 'Registration failed: ${e.message}';
      }
      launchSupportEmail();
      _showErrorDialog(errorMessage);
    } catch (e) {
      // Handle other errors (e.g., Firestore issues)
      _showErrorDialog('An unexpected error occurred: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Helper to correctly encode parameters for the URI
  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }

  Future<void> sendEmailFromFlutter({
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

  void launchSupportEmail() async {
    // Use the support email from your server configuration
    const String supportEmail = 'support@hidaayat.com';

    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: _encodeQueryParameters(<String, String>{
        'subject': 'Inquiry about Gift Product',
        'body':
            'Dear Support Team,\n\nI am writing regarding the product "Distribute water bottle..."\n\n[Please enter your query here]',
      }),
    );

    // Check if the URI can be launched (important for web compatibility)
    if (await canLaunchUrl(emailLaunchUri)) {
      print("email prepaire to send");
      await launchUrl(emailLaunchUri);
    } else {
      // Fallback: If the user has no default client configured, show the address
      print('Could not launch email client. Please email: $supportEmail');
    }
  }

  // Example of how to use this function in your widget's onPressed:
  /*
ElevatedButton(
  onPressed: launchSupportEmail,
  child: const Text('Contact Support'),
)
*/

  void _showErrorDialog(String message) {
    // Implement a simple dialog to show the error message to the user
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Registration Error'),
            content: Text(message),
            actions: <Widget>[
              TextButton(
                child: const Text('Okay'),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
    );
  }

  // --- NEW FUNCTION: Saves User Data to Firestore ---
  Future<void> _saveUserDataToFirestore(User user) async {
    final String userId = user.uid;

    // Google provides Name and Email. Mobile Number is set as empty initially.
    final userData = {
      'userId': userId,
      'name': user.displayName ?? 'Hidaayath User', // Get name from Google Auth
      'email':
          user.email ?? 'no_email@provided.com', // Get email from Google Auth
      'mobileNumber': '', // Must be collected later from the user
      'registrationMethod': 'Google',
      'photoUrl': user.photoURL,
      'createdAt': FieldValue.serverTimestamp(), // Timestamp of creation
      'lastLogin': FieldValue.serverTimestamp(),
      'isProfileCompleted':
          false, // Can be set to true after mobile number is added
    };

    // Use set with SetOptions(merge: true) to create the document
    // or update it without deleting other fields if the user signs in again.
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .set(userData, SetOptions(merge: true));
      print('User data saved/updated to Firestore for UID: $userId');
    } catch (e) {
      print('Error saving user data to Firestore: $e');
    }
  }

  // --- Google Sign-In Method ---
  void _handleSignInWithGoogle() async {
    SharedPreferences pref = await SharedPreferences.getInstance();

    setState(() {
      _isLoading = true;
    });
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        _showSnackBar(
          'Google sign-in cancelled.',
          backgroundColor: Colors.orange,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      if (userCredential.user != null) {
        await _saveUserDataToFirestore(
          userCredential.user!,
        ); // <--- CALLED HERE

        await pref.setString('uid', userCredential.user!.uid.toString());
        await pref.setString('email', userCredential.user!.email.toString());

        await sendEmailFromFlutter(
          recipientEmail: userCredential.user!.email.toString(),
          subject: "Welcome to - HIDAAYAT",
          textBody: "textBody",
        );
        _showSnackBar(
          'Successfully registered with Google!',
          backgroundColor: _primaryBrandColor,
        );

        // Navigate to the Dashboard
        if (mounted) {
          Navigator.of(context).pop(); // Close the register popup
          // Navigator.of(context).pushReplacement(
          //   MaterialPageRoute(
          //     builder: (context) => const UserDashboardScreen(),
          //   ),
          // );
          context.go("/userdash");
        }
      }
      // User? user = FirebaseAuth.instance.currentUser;
      // if (user != null) {
      //   print('Google Sign-in Success: Name: ${user.displayName}');
      // }

      // _showSnackBar(
      //   'Signed in with Google successfully!',
      //   backgroundColor: Colors.green,
      // );

      // if (!mounted) return;

      // *** FIX APPLIED HERE ***
      // 1. First, explicitly close the current Register Popup dialog.
      // Navigator.of(context).pop();

      // 2. Then, navigate to the dashboard. This ensures the Navigation context
      //    is clean and the dialog is no longer blocking the view tree.
      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (context) => const UserDashboardScreen()),
      // );

      // Removed the unnecessary kIsWeb checks for reload, as standard Flutter navigation
      // is the desired behavior for all platforms after closing the dialog.
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Google sign-in failed: ${e.message}';
      if (e.code == 'account-exists-with-different-credential') {
        errorMessage =
            'An account already exists with the same email address but different sign-in credentials. Please login with the associated provider.';
      } else if (e.code == 'invalid-credential') {
        errorMessage = 'Invalid Google credential. Check Firebase setup.';
      }
      _showSnackBar(errorMessage);
      print('FIREBASE AUTH EXCEPTION: ${e.code} | ${e.message}');
    } catch (e) {
      _showSnackBar(
        'An unexpected error occurred during Google sign-in. Check your platform configuration.',
      );
      print('UNEXPECTED ERROR during Google sign-in: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- Facebook Sign-In Method ---
  void _handleSignInWithFacebook() async {
    SharedPreferences pref = await SharedPreferences.getInstance();

    setState(() {
      _isLoading = true;
    });
    try {
      final LoginResult result =
          await FacebookAuth.instance
              .login(); //FlutterFacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        final credential = FacebookAuthProvider.credential(
          accessToken.tokenString,
        );

        // Sign in to Firebase with the Facebook credential
        var userCredential = await FirebaseAuth.instance.signInWithCredential(
          credential,
        );

        // SUCCESS: The user is now logged in to Firebase.
        await pref.setString('uid', userCredential.user!.uid.toString());
        await pref.setString('email', userCredential.user!.email.toString());

        _showSnackBar(
          'Signed in with Facebook successfully!',
          backgroundColor: Colors.green,
        );

        // CRITICAL CHANGE: Explicitly navigate to the dashboard.
        if (!mounted) return;

        // FIX: Close the dialog before navigating (good practice for popups)
        Navigator.of(context).pop();

        // This explicitly navigates to the UserDashboardScreen.
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (context) => const UserDashboardScreen()),
        // );
        context.go("/userdash");
      } else if (result.status == LoginStatus.cancelled) {
        _showSnackBar('Facebook sign-in cancelled.');
      } else {
        _showSnackBar('Facebook sign-in failed: ${result.message}');
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Facebook sign-in failed: ${e.message}';
      if (e.code == 'account-exists-with-different-credential') {
        errorMessage =
            'An account already exists with the same email address but different sign-in credentials. Please login with the associated provider.';
      }
      _showSnackBar(errorMessage);
    } catch (e) {
      _showSnackBar('An unexpected error occurred during Facebook sign-in.');
      print(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- Microsoft Sign-In Method (Generic OAuth Provider Example) ---
  void _handleSignInWithMicrosoft() async {
    SharedPreferences pref = await SharedPreferences.getInstance();

    setState(() {
      _isLoading = true;
    });
    try {
      final OAuthProvider microsoftProvider = OAuthProvider('microsoft.com');

      // Using signInWithPopup is typically for web, but the Firebase Auth SDK handles platform-specific flow.
      var userCredential = await FirebaseAuth.instance.signInWithPopup(
        microsoftProvider,
      );

      await pref.setString('uid', userCredential.user!.uid.toString());
      await pref.setString('email', userCredential.user!.email.toString());

      // SUCCESS: The user is now logged in to Firebase.
      _showSnackBar(
        'Signed in with Microsoft successfully!',
        backgroundColor: Colors.green,
      );

      // CRITICAL CHANGE: Explicitly navigate to the dashboard.
      if (!mounted) return;

      // FIX: Close the dialog before navigating (good practice for popups)
      Navigator.of(context).pop();

      // This explicitly navigates to the UserDashboardScreen.
      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (context) => const UserDashboardScreen()),
      // );
      context.go("/userdash");
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Microsoft sign-in failed: ${e.message}';
      if (e.code == 'account-exists-with-different-credential') {
        errorMessage =
            'An account already exists with the same email address but different sign-in credentials. Please login with the associated provider.';
      }
      _showSnackBar(errorMessage);
    } catch (e) {
      _showSnackBar('An unexpected error occurred during Microsoft sign-in.');
      print(e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pop(); // Close current dialog
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return const LoginPopupScreen(); // Open login dialog
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;

    return Dialog(
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Container(
        width: isMobile ? screenWidth * 0.9 : 400.0,
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 5,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                Image.asset(
                  'assets/images/logo1.jpeg',
                  height: 60,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.account_circle,
                      size: 60,
                      color: _primaryBrandColor,
                    ); // Placeholder icon
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  'Create an Account',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _primaryBrandColor,
                  ),
                ),
                const Text(
                  'Sign up to get started!',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 10),

                // --- Social Sign-In Buttons ---
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _handleSignInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      side: const BorderSide(color: Colors.grey),
                    ),
                    icon: Image.network(
                      'https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg',
                      height: 24,
                      width: 24,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.g_mobiledata,
                          size: 24,
                        ); // Placeholder for Google icon
                      },
                    ),
                    label: const Text('Sign in with Google'),
                  ),
                ),
                const SizedBox(height: 12),
                // ElevatedButton(
                //   onPressed:
                //       () => sendEmailFromFlutter(
                //         recipientEmail: 'kismath77@gmail.com',
                //         subject: "Wel com to hidaayath",
                //         textBody: "this id body mail",
                //       ),
                //   child: Text("SEND EMAIL"),
                // ),
                // SizedBox(
                //   width: double.infinity,
                //   height: 48,
                //   child: OutlinedButton.icon(
                //     onPressed: _isLoading ? null : _handleSignInWithFacebook,
                //     style: OutlinedButton.styleFrom(
                //       foregroundColor: Colors.black87,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(8),
                //       ),
                //       side: const BorderSide(color: Colors.grey),
                //     ),
                //     icon: Image.network(
                //       'https://upload.wikimedia.org/wikipedia/commons/0/05/Facebook_Logo_%282019%29.png',
                //       height: 24,
                //       width: 24,
                //       errorBuilder: (context, error, stackTrace) {
                //         return const Icon(
                //           Icons.facebook,
                //           size: 24,
                //         ); // Placeholder for Facebook icon
                //       },
                //     ),
                //     label: const Text('Sign in with Facebook'),
                //   ),
                // ),
                // const SizedBox(height: 12),
                // SizedBox(
                //   width: double.infinity,
                //   height: 48,
                //   child: OutlinedButton.icon(
                //     onPressed: _isLoading ? null : _handleSignInWithMicrosoft,
                //     style: OutlinedButton.styleFrom(
                //       foregroundColor: Colors.black87,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(8),
                //       ),
                //       side: const BorderSide(color: Colors.grey),
                //     ),
                //     icon: Image.network(
                //       'https://upload.wikimedia.org/wikipedia/commons/9/96/Microsoft_logo_%282012%29.svg',
                //       height: 24,
                //       width: 24,
                //       errorBuilder: (context, error, stackTrace) {
                //         return const Icon(
                //           Icons.laptop_windows,
                //           size: 24,
                //         ); // Placeholder for Microsoft icon
                //       },
                //     ),
                //     label: const Text('Sign in with Microsoft'),
                //   ),
                // ),
                // const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account? ",
                      style: TextStyle(color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: _navigateToLogin,
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          color: _primaryBrandColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Enter your full name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(
                      Icons.person,
                      color: _primaryBrandColor,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: _primaryBrandColor,
                        width: 2,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'Enter your email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(
                      Icons.email,
                      color: _primaryBrandColor,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: _primaryBrandColor,
                        width: 2,
                      ),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(
                      Icons.lock,
                      color: _primaryBrandColor,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: _primaryBrandColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: _primaryBrandColor,
                        width: 2,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    hintText: 'Re-enter your password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(
                      Icons.lock,
                      color: _primaryBrandColor,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: _primaryBrandColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: _primaryBrandColor,
                        width: 2,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryBrandColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 5,
                    ),
                    child:
                        _isLoading
                            ? const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            )
                            : const Text(
                              'Register',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
