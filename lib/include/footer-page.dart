import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../js/js-interop.dart';
import '../widgets/hoverable-text.dart';
import '../styles/launch-url.dart';
import 'dart:js_interop';
import 'dart:js_interop_unsafe'; // for dynamic JS

class FooterPage extends StatefulWidget {
  const FooterPage({super.key});

  @override
  State<FooterPage> createState() => _FooterPageState();
}

class _FooterPageState extends State<FooterPage> {
  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(fontSize: 12, color: Colors.grey.shade700);

    return Column(
      children: [
        Container(
          color: Colors.grey.shade200,
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 0),
          width: double.infinity,
          child: Column(
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: HoverableText(
                      onTap: () {
                        // Open Terms and Conditions
                        print('Terms and Conditions clicked');
                      },
                      text: 'Terms and Conditions',
                    ),
                  ),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: HoverableText(
                      onTap: () {
                        // Open Privacy Policy
                        print('Privacy Policy clicked');
                      },
                      text: 'Privacy Policy',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
        Container(
          color: Colors.grey.shade200,
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 0),
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Developed and maintained by ',
                style: textStyle.copyWith(fontSize: 11),
                textAlign: TextAlign.center,
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: HoverableText(
                  onTap: () {
                    // _launchURL('https://your-link.com');
                    openInNewTab('https://ecodesys.net');
                  },
                  text: ' Ecode Systems.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
