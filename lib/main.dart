import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:hidaayat/firebase_options.dart';
import 'package:hidaayat/include/body.dart';
import 'package:hidaayat/locale_provider.dart';
import 'package:hidaayat/pages/contactus/contact_us_section.dart';
import 'package:hidaayat/styles/textstyle.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wx_text/wx_text.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:universal_html/html.dart' as html;

import 'animations/floating_button_animation.dart';
import 'include/about-hidaayat.dart';
import 'include/aboutus_pop.dart';
import 'include/mission.dart';
import 'include/social_media_button.dart';
import 'l10n/app_localizations.dart';
import 'pages/cart_provider.dart';
import 'pages/cart_view.dart';
import 'pages/payment_status.dart';
import 'services/auth_provider.dart';
import 'userdashboard/user_dashboard_screen.dart';
import 'widgets/gift-desc-all.dart';
import 'widgets/mobile_menu.dart';
import 'widgets/smart-food-partner.dart';
import 'widgets/user-menu-hoverbutton.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:universal_html/html.dart' as html;
// For platformViewRegistry:
import 'package:web/web.dart' as web;
import 'dart:ui_web' as ui_web;

//npm run lint -- --fix --> this is for correct the format of index.js
//flutter run -d chrome --web-browser-flag "--disable-web-security"

// 1. Create a function to consolidate all web-specific setup (optional, but clean)
void configureApp() {
  // 💥 FIX 1: Set the URL Strategy FIRST, before registering views.
  setUrlStrategy(PathUrlStrategy());

  // 2. Register the Platform View for the PayPal button
  ui_web.platformViewRegistry.registerViewFactory(
    'paypal-button-container',
    (int viewId) =>
        web.HTMLDivElement()
          ..id = 'paypal-button-container'
          ..style.setProperty('width', '100%')
          ..style.setProperty('height', '100%'),
  );
}

//flutter build web --base-href /

GoRouter _router(GlobalKey secKeyAboutus) {
  return GoRouter(
    // initialLocation: '/', // Often omitted, defaults to the root route path
    routes: [
      // --- Root Route: This loads when the user navigates to hida2025.hidaayat.com/ ---
      GoRoute(
        path: '/',
        builder:
            (context, state) =>
                HomePage(secKeyAboutus), // Your actual home page
      ),
      GoRoute(
        path: '/logout',
        builder: (context, state) => MyApp(), // Your actual home page
      ),
      GoRoute(
        path: '/userdash',
        builder:
            (context, state) => UserDashboardScreen(), // Your actual home page
      ),

      // 🎯 2. The '/payment-status' Route Mapping
      // This loads when the URL is hida2025.hidaayat.com/payment-status
      GoRoute(
        path: '/payment-status',
        builder: (context, state) {
          // Since the URL will contain query parameters (e.g., ?status=success),
          // we map the path to the widget. The logic to read the status
          // will remain inside the PaymentStatusPage's initState.
          return const PaymentStatusPage();
        },
      ),

      // Add other routes here (e.g., '/cart', '/profile')
    ],
    // Optional: Add an error builder for 404 pages
    errorBuilder:
        (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: Center(child: Text('Page not found: ${state.uri}')),
        ),
  );
}

void main() async {
  // configureApp();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // check if is running on Web
  if (kIsWeb) {
    // initialize the facebook javascript SDK
    await FacebookAuth.i.webAndDesktopInitialize(
      appId: "1400380021012962",
      cookie: true,
      xfbml: true,
      version: "v23.0",
    );
  }
  // if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
  // setWindowTitle('AYAN DESKTOP - 2025.7v');
  // await Future.delayed(Duration(milliseconds: 100));
  // setWindowMaxSize(Size.infinite);
  // setWindowFrame(Rect.fromLTWH(0, 0, 1920, 1080));
  // }
  // runApp(MyApp());

  // Use setUrlStrategy for Flutter Web navigation stability (recommended)
  setUrlStrategy(PathUrlStrategy());

  // 1. Register the Platform View using the correct 'ui_web' library
  ui_web.platformViewRegistry.registerViewFactory(
    'paypal-button-container',
    (int viewId) =>
        web.HTMLDivElement() // 2. Use web.HTMLDivElement instead of html.DivElement
          ..id = 'paypal-button-container'
          ..style.setProperty('width', '100%') // 3. Use setProperty for style
          ..style.setProperty('height', '100%'),
    // Note: Use web.HTMLDivElement for web/web.dart
  );
  runApp(
    MultiProvider(
      // The providers list holds all your necessary providers
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // 1. Your existing LocaleProvider
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
        // 2. The missing CartProvider (required by cart_view.dart)
        ChangeNotifierProvider(create: (context) => CartProvider()),
      ],
      // Your MyApp widget now has access to both providers
      child: MyApp(),
    ),
    // ChangeNotifierProvider(
    //   create: (context) => LocaleProvider(),
    //   child: MyApp(),
    // ),
  );
}

class MyApp extends StatelessWidget {
  final GlobalKey _secKeyAboutus = GlobalKey();
  @override
  Widget build(BuildContext context) {
    // Correct way to access Provider within a build method:
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp.router(
      routerConfig: _router(_secKeyAboutus),
      theme: ThemeData(textTheme: GoogleFonts.poppinsTextTheme()),
      builder:
          (context, widget) => ResponsiveWrapper.builder(
            ClampingScrollWrapper.builder(context, widget!),
            defaultScale: true,
            breakpoints: [
              ResponsiveBreakpoint.autoScale(480, name: MOBILE),
              ResponsiveBreakpoint.autoScale(800, name: TABLET),
              ResponsiveBreakpoint.autoScale(1000, name: DESKTOP),
            ],
          ),
      localizationsDelegates: [
        AppLocalizations.delegate, // Your generated delegate
        GlobalMaterialLocalizations.delegate, // Material widgets
        GlobalWidgetsLocalizations.delegate, // Basic widgets
        GlobalCupertinoLocalizations.delegate, // iOS specific widgets
      ],
      supportedLocales:
          AppLocalizations.supportedLocales, // Locales from your .arb files
      locale:
          localeProvider.locale, // The current locale managed by the provider
      // home: HomePage(_secKeyAboutus),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Your main home screen widget
class HomePage extends StatefulWidget {
  final GlobalKey _secKeyAboutus;
  const HomePage(this._secKeyAboutus);

  @override
  State<HomePage> createState() => HomePageState(_secKeyAboutus);
}

class HomePageState extends State<HomePage> {
  final GlobalKey _secKeyAboutus;
  HomePageState(this._secKeyAboutus);

  var lstLoc = [
    {"MAKKAH PROVINCE": false},
    {"MAKKAH CITY": false},
    {"MADINAH CITY": false},
  ];

  List<Map<String, dynamic>> products = [];

  int getItemsPerSlide(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width < 600) return 1;
    if (width < 1000) return 2;
    return 3;
  }

  showAboutUs(BuildContext context) {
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
                  return Scaffold(
                    appBar: AppBar(
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child: AboutUsSection(),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  showMision(BuildContext context) {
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
                  return Scaffold(
                    appBar: AppBar(
                      automaticallyImplyLeading: false,
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child: VisionMissionSection(),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  showContact(BuildContext context) {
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
                  return Scaffold(
                    appBar: AppBar(
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child: ContactUsSection(),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  showPartners(BuildContext context) {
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
                  return Scaffold(
                    appBar: AppBar(
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child: SmartFoodsPartnerWidget(),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _drawerItem(BuildContext context, String title) {
    return ListTile(
      title: Text(title),
      onTap: () {
        if (title == 'Home') {
          // final GlobalKey _secKeyAboutus = GlobalKey();
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(builder: (context) => HomePage(_secKeyAboutus)),
          // );
          context.go("/");
        } else if (title == "About") {
          showAboutUs(context);
        } else if (title == "Mission") {
          showMision(context);
        } else if (title == "Contact") {
          showContact(context);
        } else if (title == "Partner") {
          showPartners(context);
        }
        // Navigator.pop(context);
        // Handle page navigation
      },
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        final localeProvider = Provider.of<LocaleProvider>(
          context,
          listen: false,
        );

        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectLanguage),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  AppLocalizations.supportedLocales.map((locale) {
                    // Determine the flag image path for the list tile
                    String flagImagePath =
                        'assets/flags/flag_${locale.languageCode}.png';
                    String languageName;

                    if (locale.languageCode == 'en') {
                      languageName = 'English';
                    } else if (locale.languageCode == 'es') {
                      languageName = 'Spanish';
                    } else if (locale.languageCode == 'fr') {
                      languageName = 'French';
                    } else {
                      languageName = locale.languageCode;
                    }

                    return ListTile(
                      leading: Image.asset(
                        flagImagePath,
                        width: 24, // Adjust size as needed for the list tile
                        height: 24,
                        errorBuilder:
                            (context, error, stackTrace) => const Icon(
                              Icons.language,
                            ), // Fallback if flag not found
                      ),
                      title: Text(languageName),
                      onTap: () {
                        localeProvider.setLocale(locale);
                        Navigator.of(dialogContext).pop();
                      },
                    );
                  }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchWhatsApp() async {
    final String phoneNumber =
        "94777238967"; // Replace with your WhatsApp number (international format, no +)
    final String message =
        "Hello, I'm contacting you from your Flutter app!"; // Optional pre-filled message

    // Option 1: Using wa.me (recommended for broad compatibility)
    final Uri url = Uri.parse(
      "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}",
    );

    // Option 2: Using whatsapp:// (might work better on mobile, less on desktop/web)
    // final Uri url = Uri.parse("whatsapp://send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}");

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      // Handle the case where WhatsApp cannot be launched
      print('Could not launch WhatsApp for $phoneNumber');
      // Optionally show a SnackBar or AlertDialog to the user
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Could not open WhatsApp. Please check your app installation or try again.')),
      // );
    }
  }

  void _showCart(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return const CartView(); // Show the CartView
      },
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    products = [
      {
        'image': 'assets/images/gift-water.jpg',
        'title': 'Distribute water bottle in Makkah & Madinah',
        'price': '\$40.00',
        'proimg': 'assets/images/gift-water.jpg',
        // 'imgdetails':
        //     'https://firebasestorage.googleapis.com/v0/b/hidaayat.firebasestorage.app/o/water_inside.jpg?alt=media&token=c5fca8db-cec7-473b-903d-14d806eeb188',
        'imgdetails': 'assets/images/water_inside.jpg',
        'details': [
          {
            'id': 0,
            'title': "330MLx20",
            'qty': 0,
            'rate': 3.50,
            'location': lstLoc,
          },
          {
            'id': 1,
            'title': "330MLx40",
            'qty': 0,
            'rate': 7.0,
            'loaction': lstLoc,
          },
        ],
      },
      {
        'image': 'assets/images/gift-dates.jpg',
        'title': 'Distribute dates pack in Makkah & Madinah',
        'price': '\$50.00',
        'proimg': 'assets/images/gift-dates.png',
        // 'imgdetails':
        //     'https://firebasestorage.googleapis.com/v0/b/hidaayat.firebasestorage.app/o/date_inside.jpg?alt=media&token=f4642faf-a1c1-4541-913a-02b67a67f4a1',
        'imgdetails': 'assets/images/date_inside.jpg',
        'details': [
          {
            'id': 3,
            'title': "150Gx20",
            'qty': 0,
            'rate': 1.50,
            'location': lstLoc,
          },
          {
            'id': 4,
            'title': "150Gx40",
            'qty': 0,
            'rate': 3.0,
            'loaction': lstLoc,
          },
        ],
      },
      {
        'image': 'assets/images/gift-quran.jpg',
        'title': 'Distribute Quran in Makkah',
        'price': '\$75.00',
        'proimg': 'assets/images/gift-quran.png',
        'imgdetails': 'assets/images/quran_inside.jpg',
        'details': [
          {
            'id': 5,
            'title': "KITABx20",
            'qty': 0,
            'rate': 3.50,
            'location': lstLoc,
          },
          {
            'id': 6,
            'title': "KITABx40",
            'qty': 0,
            'rate': 7.0,
            'loaction': lstLoc,
          },
        ],
      },
      {
        //mat
        'image': 'assets/images/gift-mat.jpg',
        'title': 'Distribute Mat in Makkah',
        'price': '\$75.00',
        'proimg': 'assets/images/gift-mat.png',
        'imgdetails': 'assets/images/mat_inside.jpg',
        'details': [
          {
            'id': 5,
            'title': "MATx20",
            'qty': 0,
            'rate': 3.50,
            'location': lstLoc,
          },
          {
            'id': 6,
            'title': "MATx40",
            'qty': 0,
            'rate': 7.0,
            'loaction': lstLoc,
          },
        ],
      },
      {
        //umbrella
        'image': 'assets/images/gift-umbrella.jpg',
        'title': 'Distribute Umbrella in Makkah',
        'price': '\$75.00',
        'proimg': 'assets/images/gift-umbrella.png',
        'imgdetails': 'assets/images/umbrella_inside.jpg',
        'details': [
          {
            'id': 5,
            'title': "UMBx20",
            'qty': 0,
            'rate': 3.50,
            'location': lstLoc,
          },
          {
            'id': 6,
            'title': "UMBx40",
            'qty': 0,
            'rate': 7.0,
            'loaction': lstLoc,
          },
        ],
      },
      {
        'image': 'assets/images/gift-water.jpg',
        'title': 'Distribute water bottle in Makkah & Madinah',
        'price': '\$40.00',
        'proimg': 'assets/images/gift-water.jpg',
        // 'imgdetails':
        //     'https://firebasestorage.googleapis.com/v0/b/hidaayat.firebasestorage.app/o/water_inside.jpg?alt=media&token=c5fca8db-cec7-473b-903d-14d806eeb188',
        'imgdetails': 'assets/images/water_inside.jpg',
        'details': [
          {
            'id': 0,
            'title': "330MLx20",
            'qty': 0,
            'rate': 3.50,
            'location': lstLoc,
          },
          {
            'id': 1,
            'title': "330MLx40",
            'qty': 0,
            'rate': 7.0,
            'loaction': lstLoc,
          },
        ],
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Access localized strings using AppLocalizations.of(context)!
    final appLocalizations = AppLocalizations.of(context)!;

    final currentLocale = Provider.of<LocaleProvider>(context).locale;

    // Determine the language code to display, defaulting to 'EN' or the app's initial locale
    // String displayLangCode;
    // if (currentLocale != null) {
    //   displayLangCode = currentLocale.languageCode.toUpperCase();
    // } else {
    //   // Fallback to the system locale's language code if no explicit locale is set
    //   displayLangCode =
    //       Localizations.localeOf(context).languageCode.toUpperCase();
    // }

    // // Ensure the display code is max 2 characters for small FABs
    // if (displayLangCode.length > 2) {
    //   displayLangCode = displayLangCode.substring(0, 2);
    // }

    // Determine the flag image path for the FAB
    String currentFlagImagePath;
    if (currentLocale != null) {
      currentFlagImagePath =
          'assets/flags/flag_${currentLocale.languageCode}.png';
    } else {
      // Fallback to system locale's flag if no explicit locale set
      currentFlagImagePath =
          'assets/flags/flag_${Localizations.localeOf(context).languageCode}.png';
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60),
        child: NavBar(_secKeyAboutus),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // FloatingActionButton.small(
          //   onPressed: () => print("object"),
          //   backgroundColor: Colors.purple,
          //   tooltip: 'Change Language',
          //   child: Icon(Icons.language, color: Colors.purple.shade100),
          // ),
          // AnimatedFab(
          //   backgroundColor: Colors.purple,
          //   tooltip: 'Change Language',
          //   icon: Icon(Icons.language, color: Colors.purple.shade100),
          //   onPressed: () => _showLanguagePicker(context),
          // ),
          AnimatedFab(
            backgroundColor: Colors.tealAccent.withAlpha(180),
            tooltip: appLocalizations.changeLanguage,
            // <--- Here's the change for the language button's icon to use a flag!
            icon: Image.asset(
              currentFlagImagePath,
              width: 24, // Adjust size to fit in the small FAB
              height: 24,
              fit: BoxFit.cover, // Ensure the image covers the area
              // Provide an errorBuilder as a fallback in case a flag image is missing
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.language,
                  color: Colors.purple,
                ); // Fallback to language icon
              },
            ),
            onPressed: () => _showLanguagePicker(context),
          ),
          const SizedBox(height: 5),
          AnimatedFab(
            backgroundColor: Colors.green.withAlpha(180),
            tooltip: 'Leave a WhatsApp',
            icon: const Icon(FontAwesomeIcons.whatsapp),
            onPressed: () => _launchWhatsApp(),
          ),
          const SizedBox(height: 5),

          // Use the new custom SocialMediaFab here
          SocialMediaHoverFab(
            backgroundColor: Colors.blue.withAlpha(180),
            tooltip: 'Link Social Media',
            icon: const Icon(FontAwesomeIcons.photoFilm, size: 17),
          ),

          const SizedBox(height: 5),
          AnimatedFab(
            backgroundColor: Colors.cyanAccent.withAlpha(180),
            tooltip: 'Cart View',
            icon: const Icon(Icons.shopping_cart, size: 20),
            onPressed: () => _showCart(context),
          ),
        ],
      ),

      drawer:
          MediaQuery.of(context).size.width < 800
              ? Drawer(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    DrawerHeader(
                      decoration: BoxDecoration(color: Colors.teal),
                      child: Text(
                        'Menu',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    _drawerItem(context, 'Home'),
                    _drawerItem(context, 'Mission'),
                    _drawerItem(context, 'About'),
                    _drawerItem(context, 'Partner'),
                    _drawerItem(context, 'Contact'),
                  ],
                ),
              )
              : null,
      body: Stack(
        children: [
          // 1. Background Layer: Repeated Islamic Pattern
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                // Use your background image path here
                image: DecorationImage(
                  image: AssetImage(
                    'assets/images/bgh.png', // 👈 REPLACE WITH YOUR PATH
                  ),
                  repeat:
                      ImageRepeat.repeat, // 👈 This makes the pattern repeat
                  scale: 0.5, // Adjust scale if the pattern is too large/small
                  // Optional: Adjust color filter for subtle effect
                  // colorFilter: ColorFilter.mode(
                  //   Colors.white.withOpacity(0.05),
                  //   BlendMode.dstATop,
                  // ),
                ),
                color: Colors.white, // Base color
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TopVideoBanner(),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: Text(
                      'Beautiful gifts for visitors \n to the Holy Cities'
                          .toUpperCase(),
                      textAlign: TextAlign.center,
                      style: textStyle(
                        fontsize: 24,
                        fontColor: Color.fromARGB(255, 24, 120, 115),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50.0),
                  child: Center(
                    child: Text(
                      'Hidaayat’s mission is to serve worshippers (haji’s) along the walking paths of the holy cities the Haram of Makkah al-Mukarramah, the Haram of Al-Masjid an-Nabawi in Madinah and the masjids throughout the Makkah Region, including surroundings of Makkah, taif and Jeddah (Based on your choice)',
                      textAlign: TextAlign.center,
                      style: textStyle(
                        fontsize: 13,
                        // fontColor: Color.fromARGB(255, 24, 120, 115),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: CarouselSlider.builder(
                    options: CarouselOptions(
                      height: 300,
                      viewportFraction: 1.0,
                      enableInfiniteScroll: true,
                      autoPlay: true, // Enable auto-play
                      autoPlayInterval: const Duration(seconds: 3),
                    ),
                    itemCount:
                        (products.length / getItemsPerSlide(context)).ceil(),
                    itemBuilder: (context, index, realIndex) {
                      final int itemsPerSlide = getItemsPerSlide(context);
                      final int start = index * itemsPerSlide;
                      final int end = (start + itemsPerSlide).clamp(
                        0,
                        products.length,
                      );
                      final List<Map<String, dynamic>> subset = products
                          .sublist(start, end);
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children:
                            subset.map((product) {
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  child: SizedBox(
                                    width: 150,
                                    child: _HoverZoomCard(product: product),
                                  ),
                                ),
                              );
                            }).toList(),
                      );
                    },
                  ),
                ),
                SizedBox(height: 30),
                // Padding(
                //   padding: const EdgeInsets.all(30.0),
                //   child: Center(
                //     child: Text(
                //       'Gift Water, Dates or Quran to The Guests of Mosques Throughout Makkah Al Mukarrama & Medina Al Munawara'
                //           .toUpperCase(),
                //       textAlign: TextAlign.center,
                //       style: textStyle(
                //         fontsize: 24,
                //         fontColor: Color.fromARGB(255, 24, 120, 115),
                //       ),
                //     ),
                //   ),
                // ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50.0),
                  child: Center(
                    child: WxAnimatedText(
                      duration: const Duration(milliseconds: 2500),
                      transition: WxAnimatedText.shimmer(
                        colors: [
                          Colors.black87,
                          Colors.red,
                          Colors.amber,
                          Colors.black87,
                          Colors.black87,
                        ],
                        stops: [0.0, 0.35, 0.5, 0.65, 1.0],
                      ),
                      child: WxText.bodyLarge(
                        'Special Note : Regular bottled water is not allowed to be distributed inside the Al-Haramin mosques, as only Zamzam water is served there. However, pilgrims are permitted to bring and receive our gifts by hand inside the Haram mosque.',
                        textAlign: TextAlign.center,
                        style: textStyle(
                          fontsize: 13,
                          fontColor: Color.fromARGB(255, 54, 54, 54),
                        ),
                      ),
                    ),
                    // child: Text(
                    //   'Special Note : Regular drinking water bottles are not allowed to be distributed within the Al-Haramain area Because they only serve Zamzam water \n and this water is served in the streets in Haramain where pilgrims seeks drinking water and other masjids throughout Al Haramain.',
                    //   textAlign: TextAlign.center,
                    //   style: textStyle(
                    //     fontsize: 12,
                    //     fontColor: Color.fromARGB(255, 54, 54, 54),
                    //   ),
                    // ),
                  ),
                ),
                SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Center(
                    child: Text(
                      'Prophet Muhammed (peace be upon him) said, \n“Protect yourself from hell-fire even by giving a piece of date as charity” \n(Bukhari and Muslim)',
                      textAlign: TextAlign.center,
                      style: textStyle(
                        fontsize: 13,
                        fontColor: Color.fromARGB(255, 24, 120, 115),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                // ReviewsSection(),
                // SizedBox(height: 50),
                AboutHaramainSection(_secKeyAboutus),
                DonationStats(),
                // AboutHidaayat(),
                CallToActionSection(product: products.first),
                FooterSection(),
                // SizedBox(height: 50),

                // FooterPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HoverZoomCard extends StatefulWidget {
  final Map<String, dynamic> product;

  const _HoverZoomCard({required this.product});

  @override
  State<_HoverZoomCard> createState() => _HoverZoomCardState();
}

class _HoverZoomCardState extends State<_HoverZoomCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Card(
        color: const Color.fromARGB(30, 255, 255, 255),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: _HoverZoomImage(
                  imageUrl: widget.product['image']!,
                  isHovered: _isHovered,
                ),
              ),
              // SizedBox(height: 10),
              // Text(widget.product['title']!, textAlign: TextAlign.center),
              // Text(
              //   widget.product['price']!,
              //   style: TextStyle(fontWeight: FontWeight.bold),
              // ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed:
                    () => _showGiftDialog(
                      context,
                      widget.product,
                      // widget.product['title'].toString(),
                      // widget.product['proimg'].toString(),
                    ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(
                    255,
                    24,
                    120,
                    115,
                  ), // dark green
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero, // sharp edges
                  ),
                ),
                child: Text(
                  'Send a gift',
                  style: textStyle(fontColor: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showGiftDialog(BuildContext context, Map<String, dynamic> product) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "GiftDialog",
    transitionDuration: Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 600, // 👈 Limit width
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          child: Material(
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: ProductDescription(
              product: product,
              // imgpath: product['proimg'].toString(),
              // title: product['title'].toString(),
            ), // 👈 Your custom widget
          ),
          // child: Scaffold(
          //   backgroundColor: Colors.white,
          //   body: ProductDescription(),
          // ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
  // showGeneralDialog(
  //   context: context,
  //   barrierDismissible: true,
  //   barrierLabel: "Donation Dialog",
  //   pageBuilder: (context, anim1, anim2) {
  //     return Center(
  //       child: FractionallySizedBox(
  //         widthFactor: MediaQuery.of(context).size.width < 600 ? 0.95 : 0.6,
  //         heightFactor: 0.9,
  //         child: DonationDialog(),
  //       ),
  //     );
  //   },
  // );
}

class _HoverZoomImage extends StatelessWidget {
  final String imageUrl;
  final bool isHovered;

  const _HoverZoomImage({required this.imageUrl, required this.isHovered});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: const Color.fromARGB(174, 255, 255, 255),
        ),
        child: AnimatedScale(
          scale: isHovered ? 1.1 : 1.0,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Image.asset(
            // change back to .network if needed
            imageUrl,
            width: double.infinity,
            // fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class NavBar extends StatelessWidget {
  final GlobalKey _secKeyAboutus;

  NavBar(this._secKeyAboutus);

  showAboutUs(BuildContext context) {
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
                  return Scaffold(
                    appBar: AppBar(
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child: AboutUsSection(),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  showMision(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          // shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          // backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: StatefulBuilder(
            builder: (context, StateSetter setState) {
              return LayoutBuilder(
                builder: (context, size) {
                  return Scaffold(
                    // backgroundColor: Colors.transparent,
                    appBar: AppBar(
                      // backgroundColor: Colors.transparent,
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child:
                          VisionMissionSection(), //AboutHaramainSection(_secKeyAboutus),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  showContact(BuildContext context) {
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
                  return Scaffold(
                    appBar: AppBar(
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child: ContactUsSection(),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  showPartners(BuildContext context) {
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
                  return Scaffold(
                    appBar: AppBar(
                      leading: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade900,
                          size: 35,
                        ),
                      ),
                    ),
                    body: SingleChildScrollView(
                      padding: EdgeInsets.all(10),
                      child:
                          SmartFoodsPartnerWidget(), //AboutHaramainSection(_secKeyAboutus),
                    ),
                  );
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
    bool isMobile = MediaQuery.of(context).size.width < 800;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Color.fromARGB(255, 24, 120, 115)),
      title: Row(
        children: [
          Image.asset('assets/images/logo1.jpeg', height: 40),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "hidaayat.com",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 24, 120, 115),
                ),
              ),
              Text(
                "Give a gift, gain a reward, honor the Sunnah.",
                style: TextStyle(
                  fontSize: 10,
                  color: const Color.fromARGB(255, 24, 120, 115),
                ),
              ),
            ],
          ),
        ],
      ),
      actions:
          isMobile
              ? [
                MainNavigationHoverButton(
                  secKeyAboutus: _secKeyAboutus,
                  iconColor: Color.fromARGB(255, 24, 120, 115),
                ),

                // IconButton(
                //   icon: Icon(Icons.search),
                //   iconSize: 20,
                //   onPressed: () {},
                // ),
                // IconButton(
                //   icon: Icon(FontAwesomeIcons.user),
                //   onPressed: () {},
                // ),
                UserMenuHoverButton(
                  iconColor: const Color.fromARGB(
                    255,
                    24,
                    120,
                    115,
                  ), // Pass the AppBar's icon color
                ),
              ]
              : [
                _navLink(context, "Home", _secKeyAboutus),
                _navLink(context, "Mission", _secKeyAboutus),
                _navLink(context, "Partner", _secKeyAboutus),
                _navLink(context, "About", _secKeyAboutus),
                _navLink(context, "Contact", _secKeyAboutus),
                // IconButton(
                //   icon: Icon(Icons.search),
                //   iconSize: 20,
                //   onPressed: () {},
                // ),
                // IconButton(
                //   icon: Icon(FontAwesomeIcons.user),
                //   onPressed: () {},
                // ),
                UserMenuHoverButton(
                  iconColor: const Color.fromARGB(
                    255,
                    24,
                    120,
                    115,
                  ), // Pass the AppBar's icon color
                ),
              ],
    );
  }

  Widget _navLink(
    BuildContext context,
    String title,
    GlobalKey _secKeyAboutus,
  ) {
    return TextButton(
      onPressed: () {
        if (context.mounted) {
          if (title == 'Home') {
            // final GlobalKey _secKeyAboutus = GlobalKey();
            // Navigator.pushReplacement(
            //   context,
            //   MaterialPageRoute(builder: (context) => HomePage(_secKeyAboutus)),
            // );
            context.go("/");
          } else if (title == "About") {
            showAboutUs(context);
          } else if (title == "Mission") {
            showMision(context);
          } else if (title == "Contact") {
            showContact(context);
          } else if (title == "Partner") {
            showPartners(context);
          }
        }
      },
      child: Text(
        title,
        style: textStyle(
          fontsize: 11,
          fontColor: Color.fromARGB(255, 24, 120, 115),
        ),
      ),
    );
  }
}

class TopVideoBanner extends StatefulWidget {
  @override
  _TopVideoBannerState createState() => _TopVideoBannerState();
}

class _TopVideoBannerState extends State<TopVideoBanner> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  final String iframeElementId =
      'facebook-like-iframe-${DateTime.now().microsecondsSinceEpoch}';

  @override
  void initState() {
    super.initState();

    // Directly use your Firebase Storage video URL
    const String videoUrl =
        'https://firebasestorage.googleapis.com/v0/b/hidaayat.firebasestorage.app/o/video.mp4?alt=media&token=0deca209-732b-4680-9ca5-b7ed60a144c8';

    _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));

    // Initialize the controller and store the future.
    _initializeVideoPlayerFuture = _controller
        .initialize()
        .then((_) {
          if (!mounted) return;
          _controller.setLooping(true);
          _controller.setVolume(0); // Mute for background banner
          _controller.play(); // Start playing automatically
        })
        .catchError((error) {
          print("Error initializing video from Firebase: $error");
          // You might want to show an error message or a static image fallback here
          // For example, set a flag to show an image if video fails.
        });

    // --- Iframe Injection ---
    if (html.document.getElementById(iframeElementId) == null) {
      final html.IFrameElement iframe =
          html.IFrameElement()
            ..id = iframeElementId
            ..width = '450'
            ..height = '35'
            ..style.border = 'none'
            ..style.overflow = 'hidden'
            ..srcdoc = facebookLikeIframe;

      html.document.body?.append(iframe);
    }
  }

  final String facebookLikeIframe = '''
    <iframe src="https://www.facebook.com/plugins/like.php?href=https%3A%2F%2Fdevelopers.facebook.com%2Fdocs%2Fplugins%2F&width=450&layout=standard&action=like&size=small&share=true&height=35&appId=YOUR_FACEBOOK_APP_ID"
            width="450" height="35" style="border:none;overflow:hidden"
            scrolling="no" frameborder="0" allowfullscreen="true"
            allow="autoplay; clipboard-write; encrypted-media; picture-in-picture; web-share">
    </iframe>
  ''';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            print("Failed to load video from Firebase: ${snapshot.error}");
            return SizedBox(
              width: MediaQuery.of(context).size.width,
              height: 300,
              child: Image.asset(
                'assets/images/slider3.jpg', // Fallback image if Firebase video fails
                fit: BoxFit.cover,
              ),
            );
          } else {
            return Stack(
              children: [
                AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: VideoPlayer(_controller),
                  ),
                ),
                // Your overlay content (commented out as in your original code)
                // Positioned.fill(
                //   child: Container(
                //     color: Colors.black.withOpacity(0.4),
                //     child: Center(
                //       child: Column(
                //         mainAxisSize: MainAxisSize.min,
                //         children: [
                //           Text(
                //             "Haramain Gifts",
                //             style: TextStyle(
                //               color: Colors.white,
                //               fontSize: 36,
                //               fontWeight: FontWeight.bold,
                //             ),
                //           ),
                //           SizedBox(height: 10),
                //           ElevatedButton(
                //             onPressed: () {},
                //             child: Text("Shop Now"),
                //             style: ElevatedButton.styleFrom(
                //               backgroundColor: Colors.green,
                //             ),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),
                // ),
              ],
            );
          }
        } else {
          return SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 300,
            child: const Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }
}

class ReviewsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final reviews = List.generate(5, (index) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        width: 250,
        child: Card(
          margin: EdgeInsets.symmetric(horizontal: 8),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Kismath"),
                SizedBox(height: 10),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      Icons.star,
                      color: Color.fromARGB(255, 24, 120, 115),
                      size: 16,
                    ),
                  ),
                ),
                SizedBox(height: 5),
                Text('Meal box', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Amazing, well done'),
              ],
            ),
          ),
        ),
      );
    });

    return Container(
      color: Colors.grey.shade100,
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Testimonials from the heart'.toUpperCase(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 24, 120, 115),
              ),
            ),
          ),
          SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: reviews),
          ),
        ],
      ),
    );
  }
}
