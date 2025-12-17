import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/widgets/custom_textfield.dart';
import '../../core/widgets/custom_button.dart';
import '../../services/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _auth = AuthService();
  bool _isLoading = false;
  bool _agreeToTerms = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to the Terms & Conditions')),
      );
      return;
    }

    setState(() => _isLoading = true);

    String? res = await _auth.signUp(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (res == null) {
      // Signup success
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                // Header Section
                _buildHeader(),

                const SizedBox(height: 40),

                // Signup Form
                _buildSignupForm(),

                const SizedBox(height: 24),

                // Terms & Actions
                _buildTermsAndActions(),

                const SizedBox(height: 32),

                // Footer
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Animated Logo
        Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF43F5E).withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 40,
              ),
            )
            .animate()
            .fadeIn(duration: 600.ms)
            .scale(
              duration: 800.ms,
              curve: Curves.elasticOut,
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
            ),

        const SizedBox(height: 24),

        // Welcome Text
        Column(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                  ).createShader(bounds),
                  child: const Text(
                    'Join ReadLess AI',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your account and start your AI document journey',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            )
            .animate()
            .fadeIn(delay: 200.ms, duration: 600.ms)
            .slideY(duration: 500.ms, begin: 0.3, end: 0.0),
      ],
    );
  }

  Widget _buildSignupForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Name Field
          CustomTextField(
                controller: nameController,
                hint: 'Enter your full name',
                label: 'Full Name',
                prefixIcon: Icon(
                  Icons.person_rounded,
                  color: Colors.grey.shade500,
                ),
              )
              .animate()
              .fadeIn(delay: 400.ms, duration: 500.ms)
              .slideX(duration: 400.ms, begin: -0.2, end: 0.0),

          const SizedBox(height: 16),

          // Email Field
          CustomTextField(
                controller: emailController,
                hint: 'Enter your email',
                label: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icon(
                  Icons.email_rounded,
                  color: Colors.grey.shade500,
                ),
              )
              .animate()
              .fadeIn(delay: 600.ms, duration: 500.ms)
              .slideX(duration: 400.ms, begin: -0.2, end: 0.0),

          const SizedBox(height: 16),

          // Password Field
          CustomTextField(
                controller: passwordController,
                hint: 'Create a password',
                label: 'Password',
                obscureText: true,
                prefixIcon: Icon(
                  Icons.lock_rounded,
                  color: Colors.grey.shade500,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    Icons.visibility_rounded,
                    color: Colors.grey.shade500,
                  ),
                  onPressed: () {
                    // Toggle password visibility
                  },
                ),
              )
              .animate()
              .fadeIn(delay: 800.ms, duration: 500.ms)
              .slideX(duration: 400.ms, begin: -0.2, end: 0.0),
        ],
      ),
    );
  }

  Widget _buildTermsAndActions() {
    return Column(
      children: [
        // Terms Agreement
        Row(
          children: [
            Checkbox(
              value: _agreeToTerms,
              onChanged: (value) =>
                  setState(() => _agreeToTerms = value ?? false),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              activeColor: const Color(0xFFF43F5E),
            ),
            Expanded(
              child: Wrap(
                children: [
                  Text(
                    'I agree to the ',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Navigate to terms
                    },
                    child: const Text(
                      'Terms & Conditions',
                      style: TextStyle(
                        color: Color(0xFFF43F5E),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    ' and ',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Navigate to privacy policy
                    },
                    child: const Text(
                      'Privacy Policy',
                      style: TextStyle(
                        color: Color(0xFFF43F5E),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ).animate().fadeIn(delay: 1000.ms, duration: 500.ms),

        const SizedBox(height: 20),

        // Sign Up Button
        SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSignUp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.rocket_launch_rounded, size: 20),
                        ],
                      ),
              ),
            )
            .animate()
            .fadeIn(delay: 1200.ms, duration: 500.ms)
            .slideY(duration: 400.ms, begin: 0.3, end: 0.0),

        const SizedBox(height: 16),

        // Divider
        Row(
          children: [
            Expanded(child: Divider(color: Colors.grey.shade300)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'or',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(child: Divider(color: Colors.grey.shade300)),
          ],
        ).animate().fadeIn(delay: 1400.ms, duration: 500.ms),

        const SizedBox(height: 16),

        // Social Sign Up
        SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  setState(() => _isLoading = true);

                  String? res = await _auth.signInWithGoogle();

                  setState(() => _isLoading = false);

                  if (res == null) {
                    Navigator.pushReplacementNamed(context, '/dashboard');
                  } else {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(res)));
                  }
                },

                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F172A),
                  side: const BorderSide(color: Colors.grey),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.g_mobiledata_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Sign up with Google',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            )
            .animate()
            .fadeIn(delay: 1600.ms, duration: 500.ms)
            .slideY(duration: 400.ms, begin: 0.3, end: 0.0),
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        TextButton(
          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFFF43F5E)),
          child: const Text(
            'Sign in',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 1800.ms, duration: 500.ms);
  }
}
