import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <--- NEW: Import Firestore
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; // Required for FaIcon

import '../userdashboard/user_dashboard_screen.dart'; // Import the Dashboard screen
import 'login_popup_screen.dart'; // Import to navigate back to Login

class RegisterPopupScreen extends StatefulWidget {
  const RegisterPopupScreen({Key? key}) : super(key: key);

  @override
  State<RegisterPopupScreen> createState() => _RegisterPopupScreenState();
}

class _RegisterPopupScreenState extends State<RegisterPopupScreen> {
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
    // ... (Your existing email/password registration logic)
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

  // --- UPDATED FUNCTION: Google Sign-In with Firestore Saving ---
  void _signInWithGoogle() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        // User cancelled the sign in
        _showSnackBar(
          'Google Sign-In cancelled.',
          backgroundColor: Colors.orange,
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      // --- CRITICAL STEP: Save/Update user data in Firestore ---
      if (userCredential.user != null) {
        await _saveUserDataToFirestore(
          userCredential.user!,
        ); // <--- CALLED HERE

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
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? 'Google Sign-In failed.');
    } catch (e) {
      _showSnackBar('An unknown error occurred: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ... (Your existing _signInWithFacebook logic)

  @override
  Widget build(BuildContext context) {
    // ... (Your existing build method with form fields)
    return PopScope(
      canPop: true,
      child: Center(
        child: SingleChildScrollView(
          child: AlertDialog(
            title: const Text('Register'),
            content: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Existing Form Fields (Name, Email, Password, Confirm Password)
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    obscureText: _obscurePassword,
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                    obscureText: _obscureConfirmPassword,
                    validator: (value) {
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 24),
                  // Existing Register Button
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
                  const SizedBox(height: 16),
                  const Text(
                    'Or register with',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // Google Sign-In button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed:
                          _signInWithGoogle, // <-- UPDATED: Now saves to Firestore
                      icon: const FaIcon(
                        FontAwesomeIcons.google,
                        color: Color.fromARGB(255, 66, 133, 244),
                      ),
                      label: const Text('Sign in with Google'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black,
                        side: const BorderSide(color: Colors.grey),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),

                  // Facebook Sign-In button placeholder
                  const SizedBox(height: 16),
                  // ... (Existing Facebook Sign-In button logic)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
