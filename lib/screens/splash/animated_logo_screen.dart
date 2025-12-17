import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedLogoScreen extends StatefulWidget {
  const AnimatedLogoScreen({super.key});

  @override
  State<AnimatedLogoScreen> createState() => _AnimatedLogoScreenState();
}

class _AnimatedLogoScreenState extends State<AnimatedLogoScreen> {
  bool _showWelcomeText = false;

  @override
  void initState() {
    super.initState();

    // Show welcome text after 1 second
    Future.delayed(1000.ms, () {
      if (!mounted) return;
      setState(() {
        _showWelcomeText = true;
      });
    });

    // Navigate after 2.5 seconds
    Future.delayed(2500.ms, () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/onboarding');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Light background
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Main Logo with Optimized Animations
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer Glow Pulse
                Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(
                              0xFFF43F5E,
                            ).withOpacity(0.1), // Rose with low opacity
                            Colors.transparent,
                          ],
                        ),
                      ),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scale(
                      duration: 1500.ms,
                      begin: const Offset(0.9, 0.9),
                      end: const Offset(1.1, 1.1),
                    ),

                // Main Logo
                Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF0F172A),
                            Color(0xFFF43F5E),
                          ], // Your brand gradient
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF43F5E).withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 3,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 1,
                            offset: const Offset(0, 2),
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
                    ),
              ],
            ),

            const SizedBox(height: 40),

            // App Name
            ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                  ).createShader(bounds),
                  child: const Text(
                    'ReadLess AI',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white, // Will be overridden by gradient
                      letterSpacing: 1.2,
                    ),
                  ),
                )
                .animate()
                .fadeIn(duration: 800.ms)
                .slideY(duration: 600.ms, begin: 0.5, end: 0.0),

            const SizedBox(height: 20),

            // Welcome Text
            if (_showWelcomeText)
              Column(
                    children: [
                      Text(
                        'AI-Powered Document Intelligence',
                        style: TextStyle(
                          fontSize: 16,
                          color:
                              Colors.grey.shade700, // Dark gray for light theme
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Summarize • Analyze • Transform',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600, // Medium gray
                          fontWeight: FontWeight.w300,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .scale(
                    begin: const Offset(0.9, 0.9),
                    end: const Offset(1.0, 1.0),
                  ),
          ],
        ),
      ),

      // Bottom branding
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'AI-Powered',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'by Muhammad Ismaeel',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
