import 'dart:async';
import 'package:flutter/material.dart';

class AutoImageSlider extends StatefulWidget {
  const AutoImageSlider({Key? key}) : super(key: key);

  @override
  State<AutoImageSlider> createState() => _AutoImageSliderState();
}

class _AutoImageSliderState extends State<AutoImageSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;

  final List<String> imageUrls = [
    'https://your-first-image-url.com/image1.jpg',
    'https://your-second-image-url.com/image2.jpg',
    'https://your-third-image-url.com/image3.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < imageUrls.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsive width and height
    double width = MediaQuery.of(context).size.width; // * 0.8;
    double height = width * 0.5; // Aspect ratio 16:9 feel

    return Center(
      child: SizedBox(
        width: width,
        height: height,
        child: PageView.builder(
          controller: _pageController,
          itemCount: imageUrls.length,
          itemBuilder: (context, index) {
            return Image.network(imageUrls[index], fit: BoxFit.cover);
          },
        ),
      ),
    );
  }
}
