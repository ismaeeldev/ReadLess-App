import 'package:flutter/material.dart';

class DocumentHealthScore {
  final double overallScore;
  final double readabilityScore;
  final double structureScore;
  final double clarityScore;
  final String summary;
  final Map<String, String> recommendations;

  const DocumentHealthScore({
    required this.overallScore,
    required this.readabilityScore,
    required this.structureScore,
    required this.clarityScore,
    required this.summary,
    required this.recommendations,
  });

  String get scoreCategory {
    if (overallScore >= 0.9) return 'Excellent';
    if (overallScore >= 0.7) return 'Good';
    if (overallScore >= 0.5) return 'Fair';
    return 'Needs Improvement';
  }

  Color get scoreColor {
    if (overallScore >= 0.9) return const Color(0xFF10B981); // Green
    if (overallScore >= 0.7) return const Color(0xFFF59E0B); // Amber
    if (overallScore >= 0.5) return const Color(0xFFF97316); // Orange
    return const Color(0xFFEF4444); // Red
  }

  String get scoreEmoji {
    if (overallScore >= 0.9) return '🟢';
    if (overallScore >= 0.7) return '🟡';
    if (overallScore >= 0.5) return '🟠';
    return '🔴';
  }

  // Mock data for demonstration
  static DocumentHealthScore mock() {
    return DocumentHealthScore(
      overallScore: 0.78,
      readabilityScore: 0.82,
      structureScore: 0.65,
      clarityScore: 0.87,
      summary:
          'Your document shows good readability and clarity, but could benefit from better structural organization with more headings and bullet points.',
      recommendations: {
        'Structure': 'Add more section headings',
        'Readability': 'Shorten some long sentences',
        'Clarity': 'Excellent job on clear language',
      },
    );
  }
}
