import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../main.dart';
import '../styles/textstyle.dart';

// Add this new class to main.dart
class MainNavigationHoverButton extends StatelessWidget {
  final GlobalKey secKeyAboutus;
  final Color iconColor;

  const MainNavigationHoverButton({
    required this.secKeyAboutus,
    required this.iconColor,
  });

  // Use the same dialog functions as NavBar/HomePageState
  // NOTE: In a clean architecture, these dialogs should be centralized,
  // but for a quick fix, we call the HomePageState methods indirectly via context.
  void _handleNavigation(BuildContext context, String title) {
    // We need a reference to HomePageState's methods, but since we can't
    // easily access a stateful widget's methods from a stateless widget,
    // we'll rely on GoRouter for 'Home' and Dialogs for the others.

    // Get the nearest HomePageState (or just rely on the existing NavBar logic,
    // which relies on showing dialogs).
    final NavBar navBar = NavBar(secKeyAboutus);

    if (title == 'Home') {
      context.go("/");
    } else if (title == "About") {
      navBar.showAboutUs(context);
    } else if (title == "Mission") {
      navBar.showMision(context);
    } else if (title == "Contact") {
      navBar.showContact(context);
    } else if (title == "Partner") {
      navBar.showPartners(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (String result) {
        _handleNavigation(context, result);
      },
      icon: Icon(Icons.menu, color: iconColor, size: 20), // Hamburger icon
      tooltip: 'Main Menu',
      itemBuilder:
          (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(value: 'Home', child: Text('Home')),
            PopupMenuItem<String>(
              value: 'Mission',
              child: Text(
                'Mission',
                style: textStyle(fontsize: 11, fontColor: Colors.teal),
              ),
            ),
            PopupMenuItem<String>(
              value: 'Partner',
              child: Text(
                'Partner',
                style: textStyle(fontsize: 11, fontColor: Colors.teal),
              ),
            ),
            PopupMenuItem<String>(
              value: 'About',
              child: Text(
                'About',
                style: textStyle(fontsize: 11, fontColor: Colors.teal),
              ),
            ),
            PopupMenuItem<String>(
              value: 'Contact',
              child: Text(
                'Contact',
                style: textStyle(fontsize: 11, fontColor: Colors.teal),
              ),
            ),
          ],
    );
  }
}
