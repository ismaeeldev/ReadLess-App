import 'package:flutter/material.dart';

class SubscriptionPlan {
  final String name;
  final double price;
  final String period;
  final List<String> features;
  final Map<String, int> limitations;
  final bool isPopular;
  final Color gradientStart;
  final Color gradientEnd;

  const SubscriptionPlan({
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    required this.limitations,
    this.isPopular = false,
    required this.gradientStart,
    required this.gradientEnd,
  });

  String get priceDisplay => price == 0 ? 'Free' : '\$$price';
}

class UserModel {
  final String name;
  final String email;
  final String avatarUrl;
  final SubscriptionPlan currentPlan;
  final DateTime planExpiry;
  final Map<String, int> usageStats;

  const UserModel({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.currentPlan,
    required this.planExpiry,
    required this.usageStats,
  });

  bool get isPlanExpired => planExpiry.isBefore(DateTime.now());
  bool get canUpgrade => currentPlan.name != 'Enterprise';

  // Mock data for testing
  static UserModel mock() {
    return UserModel(
      name: 'MR Ismaeel',
      email: 'ismaeel@example.com',
      avatarUrl: 'assets/images/avatar.svg',
      currentPlan: SubscriptionPlan(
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
      planExpiry: DateTime.now().add(const Duration(days: 30)),
      usageStats: {'pdfsUsed': 12, 'summariesUsed': 47, 'chatsUsed': 23},
    );
  }
}
