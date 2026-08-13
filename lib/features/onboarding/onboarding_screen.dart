import 'package:evently/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/firebase_functions.dart';
import '../../providers/theme_provider.dart';
import '../../core/widgets/app_colors.dart';
import '../../core/widgets/firebase_functions.dart';
import '../login/login.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const String routeName = '/onboarding';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedLanguage = 'English';

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      type: PageType.language,
      title: 'Personalize',
      description: 'Choose your preferred theme and language to get started with a comfortable, tailored experience that suits your style.',
      imagePath: 'assets/images/being-creative.png',
    ),
    OnboardingPage(
      type: PageType.content,
      title: 'Find Events That Inspire You',
      description: 'Dive into a world of events crafted to fit your unique interests. Whether you\'re into live music, art workshops, professional networking, or simply discovering new experiences, we have something for everyone. Our curated recommendations will help you explore, connect, and make the most of every opportunity around you.',
      imagePath: 'assets/images/1illustration.png',
    ),
    OnboardingPage(
      type: PageType.content,
      title: 'Effortless Event Planning',
      description: 'Take the hassle out of organizing events with our all-in-one planning tools. From setting up invites and managing RSVPs to scheduling reminders and coordinating details, we\'ve got you covered. Plan with ease and focus on what matters – creating an unforgettable experience for you and your guests.',
      imagePath: 'assets/images/2illustraion.png',
    ),
    OnboardingPage(
      type: PageType.content,
      title: 'Connect with Friends & Share Moments',
      description: 'Make every event memorable by sharing the experience with others. Our platform lets you invite friends, keep everyone in the loop, and celebrate moments together. Capture and share the excitement with your network, so you can relive the highlights and cherish the memories.',
      imagePath: 'assets/images/3illustration.png',
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToNextScreen();
    }
  }

  void _skipOnboarding() {
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() {
    final user = FirebaseFunctions.getCurrentUser();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => user != null ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final appColors = themeProvider.colors;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios,
                        size: 20,
                        color: appColors.primaryColor(),
                      ),
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                    )
                  else
                    const SizedBox(width: 48),

                  Text(
                    'EVENTLY',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: appColors.primaryColor(),
                      letterSpacing: 1,
                    ),
                  ),

                  if (_currentPage > 0 && _currentPage < _pages.length - 1)
                    TextButton(
                      onPressed: _skipOnboarding,
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 16,
                          color: appColors.greyColor(),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  if (page.type == PageType.language) {
                    return _buildLanguagePage(page, appColors, themeProvider);
                  } else {
                    return _buildContentPage(page, appColors);
                  }
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  if (_currentPage > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length - 1,
                            (index) {
                          final pageIndex = index + 1;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == pageIndex ? 30 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: _currentPage == pageIndex
                                  ? appColors.primaryColor()
                                  : appColors.greyColor().withOpacity(0.3),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appColors.primaryColor(),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? 'Get started'
                            : _currentPage == 0
                            ? "Let's start"
                            : 'Next',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguagePage(OnboardingPage page, AppColors appColors, ThemeProvider themeProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            page.imagePath,
            height: 343,
            width: 343,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 343,
              height: 343,
              color: Colors.grey.shade200,
              child: const Center(
                child: Text('Image not found'),
              ),
            ),
          ),
          const SizedBox(height: 30),

          Text(
            page.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: appColors.primaryColor(),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            page.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: appColors.greyColor(),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLanguageButton('English', true, appColors),
              const SizedBox(width: 12),
              _buildLanguageButton('Arabic', false, appColors),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildThemeButton('Light', Icons.light_mode, themeProvider, appColors),
              const SizedBox(width: 12),
              _buildThemeButton('Dark', Icons.dark_mode, themeProvider, appColors),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageButton(String language, bool isSelected, AppColors appColors) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLanguage = language;
        });
      },
      child: Container(
        width: 60,
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: _selectedLanguage == language
              ? appColors.primaryColor()
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _selectedLanguage == language
                ? appColors.primaryColor()
                : appColors.greyColor().withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            language,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _selectedLanguage == language
                  ? Colors.white
                  : appColors.greyColor(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemeButton(String themeName, IconData icon, ThemeProvider themeProvider, AppColors appColors) {
    bool isSelected = (themeName == 'Light' && themeProvider.themeMode == ThemeMode.light) ||
        (themeName == 'Dark' && themeProvider.themeMode == ThemeMode.dark);

    return GestureDetector(
      onTap: () {
        if (themeName == 'Light') {
          themeProvider.changeTheme(ThemeMode.light);
        } else {
          themeProvider.changeTheme(ThemeMode.dark);
        }
      },
      child: Container(
        width: 60,
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: isSelected
              ? appColors.primaryColor()
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? appColors.primaryColor()
                : appColors.greyColor().withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 12,
              color: isSelected ? Colors.white : appColors.greyColor(),
            ),
            const SizedBox(width: 4),
            Text(
              themeName,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : appColors.greyColor(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentPage(OnboardingPage page, AppColors appColors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            page.imagePath,
            height: 343,
            width: 343,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 343,
              height: 343,
              color: Colors.grey.shade200,
              child: const Center(
                child: Text('Image not found'),
              ),
            ),
          ),
          const SizedBox(height: 30),

          Text(
            page.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: appColors.primaryColor(),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            page.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: appColors.greyColor(),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

enum PageType { language, content }

class OnboardingPage {
  final PageType type;
  final String title;
  final String description;
  final String imagePath;

  OnboardingPage({
    required this.type,
    required this.title,
    required this.description,
    required this.imagePath,
  });
}