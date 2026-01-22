import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';

/// Onboarding Flow Screen
/// Introduces restaurant partners to core app benefits through three engaging slides
/// Features swipe gestures, page indicators, and smooth transitions
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({Key? key}) : super(key: key);

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Onboarding slides data
  final List<Map<String, dynamic>> _slides = [
    {
      "title": "Manage Orders Seamlessly",
      "description":
          "Accept, track, and complete orders in real-time. Never miss a customer request with instant notifications.",
      "image":
          "https://images.unsplash.com/photo-1730581104348-515a2709e4a7",
      "semanticLabel":
          "Modern restaurant kitchen with chefs preparing food at stainless steel counters under bright overhead lighting",
    },
    {
      "title": "Control Your Menu Instantly",
      "description":
          "Update dishes, prices, and availability on the go. Keep your menu fresh and accurate at all times.",
      "image":
          "https://images.unsplash.com/photo-1586386603772-0f97c39d8953",
      "semanticLabel":
          "Colorful array of fresh food ingredients including vegetables, herbs, and spices arranged on a wooden cutting board",
    },
    {
      "title": "Track Your Earnings",
      "description":
          "Monitor daily revenue, view detailed analytics, and manage payouts. Grow your business with data-driven insights.",
      "image":
          "https://images.unsplash.com/photo-1504868584819-f8e8b4b6d7e3",
      "semanticLabel":
          "Business analytics dashboard showing colorful graphs and charts on a laptop screen with financial data visualization",
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
    HapticFeedback.lightImpact();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _navigateToLogin();
    }
  }

  void _skipOnboarding() {
    _navigateToLogin();
  }

  void _navigateToLogin() {
    Navigator.pushReplacementNamed(context, '/login-screen');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            _buildSkipButton(theme, isLight),

            // Page view with slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  return _buildSlide(
                    context,
                    _slides[index],
                    theme,
                    isLight,
                  );
                },
              ),
            ),

            // Page indicators
            _buildPageIndicators(theme, isLight),

            SizedBox(height: 3.h),

            // Next/Get Started button
            _buildActionButton(theme, isLight),

            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSkipButton(ThemeData theme, bool isLight) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      child: Align(
        alignment: Alignment.topRight,
        child: TextButton(
          onPressed: _skipOnboarding,
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          ),
          child: Text(
            'Skip',
            style: theme.textTheme.labelLarge?.copyWith(
              color: isLight
                  ? AppTheme.textMediumEmphasisLight
                  : AppTheme.textMediumEmphasisDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSlide(
    BuildContext context,
    Map<String, dynamic> slide,
    ThemeData theme,
    bool isLight,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration
          Container(
            width: 80.w,
            height: 30.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: isLight ? AppTheme.shadowLight : AppTheme.shadowDark,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CustomImageWidget(
                imageUrl: slide["image"] as String,
                width: 80.w,
                height: 30.h,
                fit: BoxFit.cover,
                semanticLabel: slide["semanticLabel"] as String,
              ),
            ),
          ),

          SizedBox(height: 6.h),

          // Title
          Text(
            slide["title"] as String,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: isLight
                  ? AppTheme.textHighEmphasisLight
                  : AppTheme.textHighEmphasisDark,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 2.h),

          // Description
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Text(
              slide["description"] as String,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isLight
                    ? AppTheme.textMediumEmphasisLight
                    : AppTheme.textMediumEmphasisDark,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicators(ThemeData theme, bool isLight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _slides.length,
        (index) => AnimatedContainer(
          duration: Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(horizontal: 1.w),
          width: _currentPage == index ? 8.w : 2.w,
          height: 1.h,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? (isLight ? AppTheme.primaryRedLight : AppTheme.primaryRedDark)
                : (isLight
                    ? AppTheme.borderGrayLight
                    : AppTheme.borderGrayDark),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(ThemeData theme, bool isLight) {
    final isLastPage = _currentPage == _slides.length - 1;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: SizedBox(
        width: double.infinity,
        height: 6.h,
        child: ElevatedButton(
          onPressed: _nextPage,
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isLight ? AppTheme.primaryRedLight : AppTheme.primaryRedDark,
            foregroundColor: isLight ? AppTheme.whiteLight : AppTheme.whiteDark,
            elevation: 2,
            shadowColor: isLight ? AppTheme.shadowLight : AppTheme.shadowDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            isLastPage ? 'Get Started' : 'Next',
            style: theme.textTheme.labelLarge?.copyWith(
              color: isLight ? AppTheme.whiteLight : AppTheme.whiteDark,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
