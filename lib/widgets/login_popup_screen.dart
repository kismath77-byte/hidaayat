import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../userdashboard/user_dashboard_screen.dart';
import 'forgot_password_popup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import 'register_popup_screen.dart';

class LoginPopupScreen extends StatefulWidget {
  const LoginPopupScreen({Key? key}) : super(key: key);

  @override
  State<LoginPopupScreen> createState() => _LoginPopupScreenState();
}

class _LoginPopupScreenState extends State<LoginPopupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Define your brand color
  static const Color _primaryBrandColor = Color.fromARGB(255, 24, 120, 115);

  // void _handleLogin() async {
  //   if (_formKey.currentState?.validate() ?? false) {
  //     setState(() {
  //       _isLoading = true;
  //     });

  //     // Simulate a network request
  //     await Future.delayed(const Duration(seconds: 2));

  //     setState(() {
  //       _isLoading = false;
  //     });

  //     // Here you would implement your actual authentication logic
  //     // For demonstration, let's just print the credentials
  //     print('Email: ${_emailController.text}');
  //     print('Password: ${_passwordController.text}');

  //     if (_emailController.text == 'kismath77@hotmail.com' &&
  //         _passwordController.text == '123456') {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Login Successful!'),
  //           backgroundColor: Colors.green,
  //         ),
  //       );
  //       Navigator.of(context).pop(); // Close the login dialog
  //       // <--- NAVIGATE TO DASHBOARD ---
  //       Navigator.pushReplacement(
  //         // Use pushReplacement to replace the current route
  //         context,
  //         MaterialPageRoute(builder: (context) => const UserDashboardScreen()),
  //       );
  //       // <---------------------------
  //     } else {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Invalid Credentials.'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }

  //     // If login is successful, dismiss the dialog
  //     // Navigator.of(context).pop();

  //     // For demonstration: show success/failure message
  //     // ScaffoldMessenger.of(context).showSnackBar(
  //     //   SnackBar(
  //     //     content: Text(
  //     //       _emailController.text == 'test@example.com' &&
  //     //               _passwordController.text == 'password'
  //     //           ? 'Login Successful!'
  //     //           : 'Invalid Credentials.',
  //     //     ),
  //     //     backgroundColor:
  //     //         _emailController.text == 'test@example.com' &&
  //     //                 _passwordController.text == 'password'
  //     //             ? Colors.green
  //     //             : Colors.red,
  //     //   ),
  //     // );

  //     // if (_emailController.text == 'test@example.com' &&
  //     //     _passwordController.text == 'password') {
  //     //   Navigator.of(context).pop(); // Dismiss after successful login
  //     // }
  //   }
  // }

  void _handleLogin() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Attempt to sign in with Firebase
        var cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(), // Trim whitespace from email
          password: _passwordController.text,
        );

        String? userId = cred.user?.uid.toString();
        String? userEmail = cred.user?.email.toString();

        // If sign-in is successful, Firebase automatically handles session persistence.
        // Navigate to the dashboard and show success message.

        // Check if the widget is still in the tree

        print("USER ID ::: $userId");
        print("USER email ::: $userEmail");
        if (userId != null) {
          await pref.setString('uid', userId);
          await pref.setString('email', userEmail!);
        }

        // Pop the current dialog and then navigate to the dashboard
        Future.microtask(() {
          if (mounted) {
            Navigator.of(context).pop();
            context.go('/userdash');

            // ScaffoldMessenger.of(context).showSnackBar(
            //   const SnackBar(
            //     content: Text('Login Successful!'),
            //     backgroundColor: Colors.green,
            //   ),
            // );
          }
        });
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => const UserDashboardScreen(),
        //   ),
        // );
      } on FirebaseAuthException catch (e) {
        // Handle Firebase authentication errors
        String errorMessage;
        if (e.code == 'user-not-found') {
          errorMessage = 'No user found for that email.';
        } else if (e.code == 'wrong-password') {
          errorMessage = 'Wrong password provided for that user.';
        } else if (e.code == 'invalid-email') {
          errorMessage = 'The email address is not valid.';
        } else {
          errorMessage = 'An error occurred: ${e.message}';
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        // Handle any other unexpected errors
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An unexpected error occurred: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        // Ensure isLoading is set to false regardless of success or failure
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // New method to navigate to Forgot Password
  void _navigateToForgotPassword() {
    Navigator.of(context).pop(); // Close Login dialog
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return const ForgotPasswordPopupScreen(); // Open Forgot Password dialog
      },
    );
  }

  // New method to navigate to Register
  void _navigateToRegister() {
    Navigator.of(context).pop(); // Close Login dialog
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return const RegisterPopupScreen(); // Open Register dialog
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Define a breakpoint for mobile/desktop view
    final bool isMobile = screenWidth < 600;

    return Dialog(
      backgroundColor: Colors.transparent, // Make dialog background transparent
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Container(
        width: isMobile ? screenWidth * 0.9 : 400.0, // Responsive width
        constraints: const BoxConstraints(
          maxWidth: 500,
        ), // Max width for larger screens
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: Colors.white, // Inner background color
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              spreadRadius: 5,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: SingleChildScrollView(
          // Added SingleChildScrollView for smaller screens/more content
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize:
                  MainAxisSize.min, // Make column only take required space
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed:
                        () => Navigator.of(context).pop(), // Close button
                  ),
                ),
                // Optional: Logo or App Name
                Image.asset(
                  'assets/images/logo1.jpeg',
                  height: 60,
                ), // Make sure your logo path is correct
                const SizedBox(height: 16),
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _primaryBrandColor,
                  ),
                ),
                const Text(
                  'Login to your account',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 32),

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
                    if (!value.contains('@')) {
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
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      // Navigate to forgot password screen
                      _navigateToForgotPassword();
                    },
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(color: _primaryBrandColor),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryBrandColor, // Button background
                      foregroundColor: Colors.white, // Text color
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
                              'Login',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: () {
                        // Navigate to registration screen
                        print('Register clicked');
                        _navigateToRegister();
                        // Navigator.of(context).pop(); // Close login dialog first
                        // Navigator.push(context, MaterialPageRoute(builder: (context) => RegistrationScreen()));
                      },
                      child: const Text(
                        'Register',
                        style: TextStyle(
                          color: _primaryBrandColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
