import 'dart:math' as math;

/// Pure Dart correlation engine.
/// All methods take raw [double] series and return Pearson r ∈ [−1, 1].
class CorrelationEngine {
  /// Pearson correlation between two equal-length series.
  /// Returns null if series are too short or have zero variance.
  static double? pearson(List<double> x, List<double> y) {
    assert(x.length == y.length, 'Series must be the same length');
    final n = x.length;
    if (n < 5) return null; // not enough data

    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = y.reduce((a, b) => a + b) / n;

    double cov = 0, varX = 0, varY = 0;
    for (int i = 0; i < n; i++) {
      final dx = x[i] - meanX;
      final dy = y[i] - meanY;
      cov  += dx * dy;
      varX += dx * dx;
      varY += dy * dy;
    }

    final denom = math.sqrt(varX * varY);
    if (denom == 0) return null;
    return cov / denom;
  }

  /// Generates a human-readable insight string from a correlation.
  static String buildInsightHeadline({
    required String metricA,  // e.g., "sleep"
    required String metricB,  // e.g., "productivity"
    required double r,
    required double magnitude, // absolute value of impact, in user's units
    required String unit,       // e.g., "%"
  }) {
    final direction = r > 0 ? 'more' : 'less';
    final pct = (magnitude * 100).round();
    return 'You are $pct$unit $direction $metricB on days after good $metricA.';
  }
}
