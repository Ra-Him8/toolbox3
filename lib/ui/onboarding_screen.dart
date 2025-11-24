import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // Tour Content
  final List<Map<String, dynamic>> _pages = [
    {
      "title": "Welcome to Image Toolbox",
      "desc": "A professional, high-performance image processing suite powered by C++.",
      "icon": Icons.rocket_launch_rounded,
      "color": Colors.blueAccent,
    },
    {
      "title": "Geometric Precision",
      "desc": "Rotate, Resize, Skew, and Translate your images with pixel-perfect accuracy.",
      "icon": Icons.architecture_rounded,
      "color": Colors.orangeAccent,
    },
    {
      "title": "Advanced Filters",
      "desc": "Apply Gamma Correction, Log Transforms, and Bit-Plane Slicing instantly.",
      "icon": Icons.filter_b_and_w_rounded,
      "color": Colors.greenAccent,
    },
    {
      "title": "Blazing Fast",
      "desc": "We use Native C++ and BMP encoding for real-time results without lag.",
      "icon": Icons.speed_rounded,
      "color": Colors.redAccent,
    },
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Row(
        children: [
          // LEFT: Carousel
          Expanded(
            flex: 3,
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (idx) => setState(() => _currentPage = idx),
              itemCount: _pages.length,
              itemBuilder: (context, index) {
                return _buildSlide(_pages[index]);
              },
            ),
          ),

          // RIGHT: Navigation Panel
          Container(
            width: 350,
            color: const Color(0xFF1E1E1E),
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Indicators
                Row(
                  children: List.generate(_pages.length, (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 8),
                    height: 8,
                    width: _currentPage == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? _pages[_currentPage]['color'] : Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )),
                ),
                const Spacer(),

                Text(
                  _currentPage == _pages.length - 1 ? "Ready?" : "Next Step",
                  style: const TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 1.5),
                ),
                const SizedBox(height: 10),
                Text(
                  _pages[_currentPage]['title'],
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _controller.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.easeOutQuint);
                      } else {
                        _finishOnboarding();
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _pages[_currentPage]['color'],
                      foregroundColor: Colors.black,
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? "Get Started" : "Next",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const Spacer(),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSlide(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(data['icon'], size: 150, color: data['color']),
          const SizedBox(height: 40),
          Text(
            data['title'],
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Text(
            data['desc'],
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 18, height: 1.5),
          ),
        ],
      ),
    );
  }
}