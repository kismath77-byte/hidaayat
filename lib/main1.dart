import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:hidaayat/styles/textstyle.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:video_player/video_player.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  final List<Map<String, String>> products = [
    {
      'image': 'assets/images/gift-dates.png',
      'title': 'Distribute Energizer Bags in Makkah',
      'price': '\$75.00',
    },
    {
      'image': 'assets/images/gift-watar.png',
      'title': 'Distribute Umbrellas in Makkah & Madinah',
      'price': '\$40.00',
    },
    {
      'image': 'assets/images/gift-quran.png',
      'title': 'Distribute Qurans in Makkah & Madinah',
      'price': '\$50.00',
    },
  ];

  int getItemsPerSlide(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    if (width < 600) return 1;
    if (width < 1000) return 2;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NavBar(),
            TopVideoBanner(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'Beautiful gifts for visitors \n to the Holy Cities',
                  textAlign: TextAlign.center,
                  style: textStyle(
                    fontsize: 24,
                    fontColor: Color.fromARGB(255, 24, 120, 115),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Center(
                child: Text(
                  'Hidaayat’s mission is to serve the worshippers of the Holy Mosques...'
                  ' every moment in Masjid al-Haram and Masjid an-Nabawi more meaningful.',
                  textAlign: TextAlign.center,
                  style: textStyle(
                    fontsize: 12,
                    // fontColor: Color.fromARGB(255, 24, 120, 115),
                  ),
                ),
              ),
            ),
            CarouselSlider.builder(
              options: CarouselOptions(
                height: 400,
                viewportFraction: 1.0,
                enableInfiniteScroll: true,
              ),
              itemCount: (products.length / getItemsPerSlide(context)).ceil(),
              itemBuilder: (context, index, realIndex) {
                final int itemsPerSlide = getItemsPerSlide(context);
                final int start = index * itemsPerSlide;
                final int end = (start + itemsPerSlide).clamp(
                  0,
                  products.length,
                );
                final List<Map<String, String>> subset = products.sublist(
                  start,
                  end,
                );
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                      subset.map((product) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            child: _HoverZoomCard(product: product),
                          ),
                        );
                      }).toList(),
                );
              },
            ),
            SizedBox(height: 30),
            ReviewsSection(),
          ],
        ),
      ),
    );
  }
}

class _HoverZoomCard extends StatefulWidget {
  final Map<String, String> product;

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: _HoverZoomImage(
                  imageUrl: widget.product['image']!,
                  isHovered: _isHovered,
                ),
              ),
              SizedBox(height: 10),
              Text(widget.product['title']!, textAlign: TextAlign.center),
              Text(
                widget.product['price']!,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed:
                    () => _showGiftDialog(
                      context,
                      widget.product['title'].toString(),
                    ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[800], // dark green
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero, // sharp edges
                  ),
                ),
                child: Text('Send a gift'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showGiftDialog(BuildContext context, String title) {
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          String message = "";
          return AlertDialog(
            title: Text('Send a Gift'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Confirm sending gift for "$title"'),
                TextField(
                  decoration: InputDecoration(labelText: 'Message'),
                  onChanged: (val) => setState(() => message = val),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  print('Sending gift with message: $message');
                  Navigator.of(context).pop();
                },
                child: Text('Send'),
              ),
            ],
          );
        },
      );
    },
  );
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
        decoration: BoxDecoration(),
        child: AnimatedScale(
          scale: isHovered ? 1.1 : 1.0,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Image.asset(
            // change back to .network if needed
            imageUrl,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class NavBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset('assets/images/logo.png', height: 50),
              // Icon(Icons.home),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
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
                      "Slogan asdasdass asdasdsa dsasadas",
                      style: TextStyle(
                        fontSize: 10,
                        // fontWeight: FontWeight.bold,
                        color: const Color.fromARGB(255, 24, 120, 115),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              TextButton(
                onPressed: () {},
                child: Text(
                  "Home",
                  style: textStyle(
                    fontColor: Color.fromARGB(255, 24, 120, 115),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  "Products",
                  style: textStyle(
                    fontColor: Color.fromARGB(255, 24, 120, 115),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  "About",
                  style: textStyle(
                    fontColor: Color.fromARGB(255, 24, 120, 115),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  "Contact",
                  style: textStyle(
                    fontColor: Color.fromARGB(255, 24, 120, 115),
                  ),
                ),
              ),
              Icon(Icons.search, color: Color.fromARGB(255, 24, 120, 115)),
              SizedBox(width: 10),
              Icon(
                Icons.shopping_cart_outlined,
                color: Color.fromARGB(255, 24, 120, 115),
              ),
            ],
          ),
        ],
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

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
        Uri.parse(
          'https://cdn.shopify.com/videos/c/o/v/59a2f0a8afb54dff98744e59839895ef.mp4',
        ),
      )
      ..initialize().then((_) {
        if (!mounted) return;
        _controller.setLooping(true);
        _controller.setVolume(0);
        _controller.play();
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _controller.value.isInitialized
        ? Stack(
          children: [
            AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: VideoPlayer(_controller),
              ),
            ),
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
        )
        : Container(
          width: MediaQuery.of(context).size.width,
          height: 300,
          child: Center(child: CircularProgressIndicator()),
        );
  }
}

class ReviewsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Let customers speak for us',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(3, (index) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: List.generate(
                          5,
                          (i) =>
                              Icon(Icons.star, color: Colors.green, size: 16),
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Meal box',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text('Amazing, well done'),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
