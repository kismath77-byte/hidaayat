import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:hidaayat/services/auth.dart';
import 'package:hidaayat/userdashboard/user_dashboard_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../styles/textstyle.dart';
import 'login_popup_screen.dart';
import 'register_popup_screen.dart';

// Added 'logout' option to the enum
enum UserMenuOption { login, register, dashboard, logout }

class UserMenuHoverButton extends StatefulWidget {
  final Color iconColor;

  const UserMenuHoverButton({Key? key, required this.iconColor})
    : super(key: key);

  @override
  State<UserMenuHoverButton> createState() => _UserMenuHoverButtonState();
}

class _UserMenuHoverButtonState extends State<UserMenuHoverButton> {
  final GlobalKey<PopupMenuButtonState<UserMenuOption>> _popupMenuKey =
      GlobalKey<PopupMenuButtonState<UserMenuOption>>();

  bool _isMenuOpen = false;

  void _showPopupMenu() {
    if (!_isMenuOpen && _popupMenuKey.currentState != null) {
      _popupMenuKey.currentState!.showButtonMenu();
    }
  }

  void _showLoginPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const LoginPopupScreen();
      },
    );
  }

  void _showRegisterPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const RegisterPopupScreen();
      },
    );
  }

  // UPDATED: Handle selection logic, including the new logout option
  void _handleUserSelection(UserMenuOption result) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    // Menu is closed automatically by PopupMenuButton on selection
    setState(() {
      _isMenuOpen = false;
    });
    print(
      'User selected: $result. Menu closed. _isMenuOpen: $_isMenuOpen',
    ); // Debugging

    // Retrieve Auth service (non-listening) for performing actions
    // final AuthProvider auth = Provider.of<AuthProvider>(context, listen: false);
    final AuthServicesFire auth = AuthServicesFire();

    switch (result) {
      case UserMenuOption.login:
        _showLoginPopup(context);
        break;
      case UserMenuOption.register:
        _showRegisterPopup(context);
        break;
      case UserMenuOption.dashboard:
        // Navigator.of(context).push(
        //   MaterialPageRoute(builder: (context) => const UserDashboardScreen()),
        // );
        showUserDashboard(context);
        break;
      case UserMenuOption.logout:
        // Perform logout
        auth.signOut();
        // Show a confirmation snackbar
        await pref.setString('uid', "");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged out successfully!'),
            duration: Duration(seconds: 2),
          ),
        );
        context.pushReplacement("/logout");

        break;
    }
  }

  showUserDashboard(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: EdgeInsets.zero,
          child: StatefulBuilder(
            builder: (context, StateSetter setState) {
              return LayoutBuilder(
                builder: (context, size) {
                  return UserDashboardScreen();
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // UPDATED: Listen to the Auth state to dynamically change the menu items
    // final AuthPeo auth = Provider.of<Auth>(context);
    final AuthServicesFire auth = AuthServicesFire();
    final bool isLoggedIn = auth.isLogged();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _showPopupMenu(),
      // onExit: (_) => setState(() => _isMenuOpen = false), // Let PopupMenuButton handle closure
      child: PopupMenuButton<UserMenuOption>(
        key: _popupMenuKey,
        tooltip: 'User Menu',
        offset: const Offset(0, 50),
        icon: Container(
          decoration: BoxDecoration(
            color: _isMenuOpen ? widget.iconColor.withOpacity(0.2) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(
            // Use different icon based on login state
            isLoggedIn ? FontAwesomeIcons.userCircle : FontAwesomeIcons.user,
            color: widget.iconColor,
            size: 15,
          ),
        ),
        onSelected: _handleUserSelection,
        onOpened: () {
          setState(() {
            _isMenuOpen = true;
          });
          print('Popup menu opened. _isMenuOpen: $_isMenuOpen'); // Debugging
        },
        onCanceled: () {
          // This is called when the user clicks outside the menu area
          setState(() {
            _isMenuOpen = false;
          });
          print(
            'Popup menu canceled (clicked away). _isMenuOpen: $_isMenuOpen',
          ); // Debugging
        },
        // UPDATED: Dynamically generate menu items based on login status
        itemBuilder: (BuildContext context) {
          if (isLoggedIn) {
            return <PopupMenuEntry<UserMenuOption>>[
              PopupMenuItem<UserMenuOption>(
                value: UserMenuOption.dashboard,
                child: Row(
                  children: [
                    const Icon(Icons.dashboard, size: 14, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(
                      'Dashboard',
                      style: textStyle(fontsize: 11, fontColor: Colors.teal),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<UserMenuOption>(
                value: UserMenuOption.logout,
                child: Row(
                  children: [
                    const Icon(Icons.logout, size: 14, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      'Logout',
                      style: textStyle(fontsize: 11, fontColor: Colors.red),
                    ),
                  ],
                ),
              ),
            ];
          } else {
            return <PopupMenuEntry<UserMenuOption>>[
              PopupMenuItem<UserMenuOption>(
                value: UserMenuOption.login,
                child: Row(
                  children: [
                    const Icon(Icons.login, size: 14, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(
                      'Login',
                      style: textStyle(fontsize: 11, fontColor: Colors.teal),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<UserMenuOption>(
                value: UserMenuOption.register,
                child: Row(
                  children: [
                    const Icon(Icons.person_add, size: 14, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(
                      'Register',
                      style: textStyle(fontsize: 11, fontColor: Colors.teal),
                    ),
                  ],
                ),
              ),
            ];
          }
        },
      ),
    );
  }
}
