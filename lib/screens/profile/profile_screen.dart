import 'package:flutter/material.dart';
// import 'package:readless/models/subscription_model.dart';
import 'package:readless/screens/splash/onboarding_screen.dart';
import '../../models/user_model.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  const ProfileScreen({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 40,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFFF43F5E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            title: const Text(
              'Profile',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),

          // Content
          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 20),

              // Profile Card
              _buildProfileCard(),

              const SizedBox(height: 24),

              // Current Plan Section
              _buildCurrentPlanSection(),

              const SizedBox(height: 24),

              // Usage Statistics
              _buildUsageStats(),

              const SizedBox(height: 24),

              // Available Plans
              _buildAvailablePlans(),

              const SizedBox(height: 24),

              // Logout Button
              _buildLogoutButton(context),

              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: AssetImage('assets/images/ismaeelProfile.png'),
            onBackgroundImageError: (exception, stackTrace) {
              debugPrint('Image failed to load: $exception');
            },
            child: Icon(Icons.person, size: 40, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          Text(
            user.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user.email,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getPlanColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _getPlanColor()),
            ),
            child: Text(
              '${user.currentPlan.name} Plan',
              style: TextStyle(
                color: _getPlanColor(),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          if (user.isPlanExpired) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 14,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Plan Expired',
                    style: TextStyle(
                      color: Colors.red.shade400,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCurrentPlanSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Plan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  user.currentPlan.gradientStart,
                  user.currentPlan.gradientEnd,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.currentPlan.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    if (user.currentPlan.isPopular) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'POPULAR',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  user.currentPlan.price == 0
                      ? 'Free Forever'
                      : '\$${user.currentPlan.price}/${user.currentPlan.period}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ...user.currentPlan.features
                    .take(3)
                    .map(
                      (feature) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                feature,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                if (user.currentPlan.features.length > 3) ...[
                  const SizedBox(height: 8),
                  Text(
                    '+ ${user.currentPlan.features.length - 3} more features',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Renews on ${_formatDate(user.planExpiry)}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Usage This Month',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildUsageItem(
                'PDFs',
                '${user.usageStats['pdfsUsed']}/${user.currentPlan.limitations['maxPdfsPerMonth']}',
                Icons.picture_as_pdf_rounded,
                Colors.red,
              ),
              _buildUsageItem(
                'Summaries',
                '${user.usageStats['summariesUsed']}/${user.currentPlan.limitations['maxSummariesPerMonth']}',
                Icons.auto_awesome_rounded,
                Colors.blue,
              ),
              _buildUsageItem(
                'Chats',
                '${user.usageStats['chatsUsed']}/${user.currentPlan.limitations['maxChatsPerMonth']}',
                Icons.chat_rounded,
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: _getUsagePercentage(),
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(_getUsageColor()),
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_getUsagePercentage() * 100).toStringAsFixed(0)}% of monthly limit used',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailablePlans() {
    final availablePlans = _getAvailablePlans()
        .where((plan) => plan.name != user.currentPlan.name)
        .toList();

    if (availablePlans.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upgrade Your Plan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          ...availablePlans.map((plan) => _buildPlanCard(plan)),
        ],
      ),
    );
  }

  Widget _buildPlanCard(SubscriptionPlan plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [plan.gradientStart, plan.gradientEnd],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.star_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${plan.price}/${plan.period}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _handleUpgrade(plan),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    // ✅ Add context parameter
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDC2626),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: const Text(
          'Log Out',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        onPressed: () => Navigator.pushAndRemoveUntil(
          context, // ✅ Use context directly instead of navigatorKey
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          (_) => false,
        ),
      ),
    );
  }

  Widget _buildUsageItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Color _getPlanColor() {
    switch (user.currentPlan.name.toLowerCase()) {
      case 'free':
        return Colors.grey;
      case 'premium':
        return Colors.amber;
      case 'enterprise':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  double _getUsagePercentage() {
    final totalUsed = user.usageStats.values.reduce((a, b) => a + b);
    final totalLimit = user.currentPlan.limitations.values.reduce(
      (a, b) => a + b,
    );
    return totalUsed / totalLimit;
  }

  Color _getUsageColor() {
    final percentage = _getUsagePercentage();
    if (percentage < 0.7) return Colors.green;
    if (percentage < 0.9) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<SubscriptionPlan> _getAvailablePlans() {
    return [
      SubscriptionPlan(
        name: 'Free',
        price: 0,
        period: 'month',
        features: [
          '2 PDFs per day',
          '5 AI Summaries monthly',
          'Basic chat support',
          'Standard processing speed',
        ],
        limitations: {
          'maxPdfsPerMonth': 60,
          'maxSummariesPerMonth': 5,
          'maxChatsPerMonth': 10,
        },
        gradientStart: const Color(0xFF6B7280),
        gradientEnd: const Color(0xFF374151),
      ),
      SubscriptionPlan(
        name: 'Premium',
        price: 9.99,
        period: 'month',
        features: [
          'Unlimited PDFs',
          'Unlimited AI Summaries',
          'Priority processing',
          'Advanced AI models',
          'Multi-PDF analysis',
          'Priority support',
        ],
        limitations: {
          'maxPdfsPerMonth': 1000,
          'maxSummariesPerMonth': 1000,
          'maxChatsPerMonth': 500,
        },
        isPopular: true,
        gradientStart: const Color(0xFFF59E0B),
        gradientEnd: const Color(0xFFD97706),
      ),
      SubscriptionPlan(
        name: 'Enterprise',
        price: 29.99,
        period: 'month',
        features: [
          'Everything in Premium',
          'Team collaboration',
          'Custom AI models',
          'API access',
          'Dedicated support',
          'Advanced analytics',
        ],
        limitations: {
          'maxPdfsPerMonth': 10000,
          'maxSummariesPerMonth': 5000,
          'maxChatsPerMonth': 2000,
        },
        gradientStart: const Color(0xFF8B5CF6),
        gradientEnd: const Color(0xFF7C3AED),
      ),
    ];
  }

  void _handleUpgrade(SubscriptionPlan plan) {
    // Implement upgrade logic
    print('Upgrading to ${plan.name} plan');
  }
}
