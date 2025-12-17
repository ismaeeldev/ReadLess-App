import 'package:flutter/material.dart';

class NavigationMenu extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;
  final VoidCallback onUploadPressed;

  const NavigationMenu({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.onUploadPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Home - 20%
          Expanded(
            flex: 2,
            child: _buildNavItem(
              0,
              Icons.home_outlined,
              Icons.home_rounded,
              'Home',
              context,
            ),
          ),

          // Summaries - 20%
          Expanded(
            flex: 2,
            child: _buildNavItem(
              1,
              Icons.article_outlined,
              Icons.article_rounded,
              'Summaries',
              context,
            ),
          ),

          // Upload Button - 20% (Center)
          Expanded(flex: 2, child: _buildUploadButton(context)),

          // Chat - 20%
          Expanded(
            flex: 2,
            child: _buildNavItem(
              2,
              Icons.chat_bubble_outline_rounded,
              Icons.chat_bubble_rounded,
              'Chat',
              context,
            ),
          ),

          // Profile - 20%
          Expanded(
            flex: 2,
            child: _buildNavItem(
              3,
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Profile',
              context,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    IconData selectedIcon,
    String label,
    BuildContext context,
  ) {
    final isSelected = currentIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected
                    ? const Color(0xFF0F172A)
                    : Colors.grey.shade600,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF0F172A)
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // Add a subtle tap feedback
          _showTapFeedback(context);
          // Call the upload callback after a small delay for better UX
          Future.delayed(const Duration(milliseconds: 100), onUploadPressed);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF43F5E).withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.upload_rounded, color: Colors.white, size: 22),
              SizedBox(height: 2),
              Text(
                'Upload',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTapFeedback(BuildContext context) {
    // You can add haptic feedback here if needed
    // HapticFeedback.lightImpact();

    // Optional: Show a small tooltip or feedback
    final snackBar = SnackBar(
      content: const Text('Opening Upload...'),
      duration: const Duration(milliseconds: 500),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.only(
        bottom: MediaQuery.of(context).size.height - 200,
        left: 20,
        right: 20,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
