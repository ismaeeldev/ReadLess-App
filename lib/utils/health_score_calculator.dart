import '../models/health_score.dart';

class HealthScoreCalculator {
  static DocumentHealthScore calculateHealthScore(String pdfText) {
    // Mock calculation - in real app, this would use AI models
    final readability = _calculateReadability(pdfText);
    final structure = _calculateStructure(pdfText);
    final clarity = _calculateClarity(pdfText);
    final overall = (readability + structure + clarity) / 3;

    return DocumentHealthScore(
      overallScore: overall,
      readabilityScore: readability,
      structureScore: structure,
      clarityScore: clarity,
      summary: _generateSummary(readability, structure, clarity),
      recommendations: _generateRecommendations(
        readability,
        structure,
        clarity,
      ),
    );
  }

  static double _calculateReadability(String text) {
    // Mock readability calculation
    final words = text.split(' ');
    final sentences = text.split('.');
    final avgSentenceLength = words.length / sentences.length;

    if (avgSentenceLength < 15) return 0.9;
    if (avgSentenceLength < 25) return 0.7;
    if (avgSentenceLength < 35) return 0.5;
    return 0.3;
  }

  static double _calculateStructure(String text) {
    // Mock structure calculation
    final hasHeadings = text.contains(
      RegExp(r'#|\b(Chapter|Section)\b', caseSensitive: false),
    );
    final hasBullets = text.contains(RegExp(r'•|\* |- '));
    final hasNumbers = text.contains(RegExp(r'\d+\.'));

    double score = 0.5;
    if (hasHeadings) score += 0.2;
    if (hasBullets) score += 0.2;
    if (hasNumbers) score += 0.1;

    return score.clamp(0.0, 1.0);
  }

  static double _calculateClarity(String text) {
    // Mock clarity calculation
    final complexWords = text
        .split(' ')
        .where((word) => word.length > 12)
        .length;
    final complexityRatio = complexWords / text.split(' ').length;

    if (complexityRatio < 0.1) return 0.9;
    if (complexityRatio < 0.2) return 0.7;
    if (complexityRatio < 0.3) return 0.5;
    return 0.3;
  }

  static String _generateSummary(
    double readability,
    double structure,
    double clarity,
  ) {
    final aspects = <String>[];
    if (readability >= 0.7) aspects.add('good readability');
    if (structure >= 0.7) aspects.add('strong structure');
    if (clarity >= 0.7) aspects.add('excellent clarity');

    if (aspects.isEmpty) {
      return 'Your document needs improvement in readability, structure, and clarity.';
    }

    return 'Your document shows ${aspects.join(', ')}. ${readability < 0.7 ? 'Consider improving sentence structure.' : ''}';
  }

  static Map<String, String> _generateRecommendations(
    double readability,
    double structure,
    double clarity,
  ) {
    final recommendations = <String, String>{};

    if (readability < 0.7) {
      recommendations['Readability'] =
          'Shorten long sentences and use simpler vocabulary';
    }

    if (structure < 0.7) {
      recommendations['Structure'] =
          'Add more headings, bullet points, and clear sections';
    }

    if (clarity < 0.7) {
      recommendations['Clarity'] = 'Reduce jargon and use more direct language';
    }

    if (recommendations.isEmpty) {
      recommendations['Overall'] =
          'Great job! Your document is well-structured and clear.';
    }

    return recommendations;
  }
}
