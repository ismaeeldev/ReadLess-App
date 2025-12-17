import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/theme/app_theme.dart';
import '../../utils/constants.dart';
import 'onboarding_model.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Logo
            Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF43F5E).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 50,
                  ),
                )
                .animate()
                .fadeIn(duration: 800.ms)
                .scale(
                  duration: 1000.ms,
                  curve: Curves.elasticOut,
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.0, 1.0),
                )
                .shake(duration: 1500.ms, hz: 2),

            const SizedBox(height: 32),

            // App Name with Gradient
            ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                  ).createShader(bounds),
                  child: const Text(
                    'ReadLess AI',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                )
                .animate()
                .fadeIn(duration: 600.ms)
                .slideY(duration: 800.ms, begin: 0.5, end: 0.0),
          ],
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();
  int currentIndex = 0;

  List<OnboardingSlide> get slides => AppConstants.onboardingSlides
      .map((e) => OnboardingSlide(image: e.$1, title: e.$2, description: e.$3))
      .toList();

  void nextPage() {
    if (currentIndex < slides.length - 1) {
      controller.nextPage(duration: 500.ms, curve: Curves.easeInOutCubic);
    } else {
      _completeOnboarding();
    }
  }

  void skipToEnd() {
    _completeOnboarding();
  }

  void _completeOnboarding() {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Header with Skip Button
              _buildHeader(),

              const SizedBox(height: 20),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  onPageChanged: (index) =>
                      setState(() => currentIndex = index),
                  itemCount: slides.length,
                  itemBuilder: (context, index) {
                    return _buildSlide(slides[index], index);
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Progress Indicator
              _buildProgressIndicator(),

              const SizedBox(height: 24),

              // Action Button
              _buildActionButton(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Logo
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),

        // Skip Button
        if (currentIndex < slides.length - 1)
          TextButton(
            onPressed: skipToEnd,
            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade600),
            child: const Text('Skip'),
          ),
      ],
    );
  }

  Widget _buildSlide(OnboardingSlide slide, int index) {
    return Column(
      children: [
        // Image Section
        Expanded(
          flex: 2,
          child:
              Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: _OnboardingImage(imagePath: slide.image),
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .scale(
                    duration: 600.ms,
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1.0, 1.0),
                  ),
        ),

        const SizedBox(height: 40),

        // Text Content
        Expanded(
          flex: 1,
          child: Column(
            children: [
              Text(
                    slide.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 500.ms)
                  .slideY(duration: 400.ms, begin: 0.3, end: 0.0),

              const SizedBox(height: 16),

              Text(
                    slide.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  )
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 500.ms)
                  .slideY(duration: 400.ms, begin: 0.3, end: 0.0),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return SmoothPageIndicator(
      controller: controller,
      count: slides.length,
      effect: ExpandingDotsEffect(
        activeDotColor: const Color(0xFFF43F5E),
        dotColor: Colors.grey.shade300,
        dotHeight: 8,
        dotWidth: 8,
        expansionFactor: 3,
        spacing: 6,
      ),
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: nextPage,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              currentIndex == slides.length - 1 ? 'Get Started' : 'Continue',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            Icon(
              currentIndex == slides.length - 1
                  ? Icons.rocket_launch_rounded
                  : Icons.arrow_forward_rounded,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingImage extends StatelessWidget {
  final String imagePath;
  const _OnboardingImage({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    if (imagePath.endsWith('.svg')) {
      return SvgPicture.asset(
        imagePath,
        width: 280,
        height: 280,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 40,
            color: Colors.grey.shade400,
          ),
        ),
      );
    }

    return Image.asset(
      imagePath,
      width: 280,
      height: 280,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          Icons.auto_awesome_rounded,
          size: 40,
          color: Colors.grey.shade400,
        ),
      ),
    );
  }
}
