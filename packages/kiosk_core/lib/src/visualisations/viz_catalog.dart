import '../test_ids.dart';

/// Clinical / performance categories for physician Visualisations.
enum VizCategory {
  mood,
  anxiety,
  stress,
  selfEsteem,
  distress,
  substance,
  attention,
  inhibition,
  workingMemory,
  processing,
  other;

  String get displayName => switch (this) {
        VizCategory.mood => 'Mood',
        VizCategory.anxiety => 'Anxiety',
        VizCategory.stress => 'Stress',
        VizCategory.selfEsteem => 'Self-Esteem',
        VizCategory.distress => 'Distress',
        VizCategory.substance => 'Substance',
        VizCategory.attention => 'Attention',
        VizCategory.inhibition => 'Inhibition',
        VizCategory.workingMemory => 'Working Memory',
        VizCategory.processing => 'Processing',
        VizCategory.other => 'Other',
      };
}

/// Static metadata for plotting and interpreting a kiosk test in Visualisations.
class VizTestMeta {
  const VizTestMeta({
    required this.testId,
    required this.category,
    required this.maxScore,
    required this.minScore,
    required this.higherIsBetter,
    this.hasSeverityBand = true,
    this.rsesNoCutoffNote = false,
  });

  final String testId;
  final VizCategory category;
  final double maxScore;
  final double minScore;
  final bool higherIsBetter;
  final bool hasSeverityBand;
  final bool rsesNoCutoffNote;
}

/// Maps test ids → visualisation metadata and interpretation helpers.
abstract final class VizCatalog {
  static const Map<String, VizTestMeta> byTestId = {
    TestIds.phq9: VizTestMeta(
      testId: TestIds.phq9,
      category: VizCategory.mood,
      maxScore: 27,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.gad7: VizTestMeta(
      testId: TestIds.gad7,
      category: VizCategory.anxiety,
      maxScore: 21,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.pss: VizTestMeta(
      testId: TestIds.pss,
      category: VizCategory.stress,
      maxScore: 40,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.rses: VizTestMeta(
      testId: TestIds.rses,
      category: VizCategory.selfEsteem,
      maxScore: 30,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
      rsesNoCutoffNote: true,
    ),
    TestIds.ghq12: VizTestMeta(
      testId: TestIds.ghq12,
      category: VizCategory.distress,
      maxScore: 12,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.ghq28: VizTestMeta(
      testId: TestIds.ghq28,
      category: VizCategory.distress,
      maxScore: 84,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.k10: VizTestMeta(
      testId: TestIds.k10,
      category: VizCategory.distress,
      maxScore: 50,
      minScore: 10,
      higherIsBetter: false,
    ),
    TestIds.srq20: VizTestMeta(
      testId: TestIds.srq20,
      category: VizCategory.distress,
      maxScore: 20,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.dass21: VizTestMeta(
      testId: TestIds.dass21,
      category: VizCategory.mood,
      maxScore: 42,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.audit: VizTestMeta(
      testId: TestIds.audit,
      category: VizCategory.substance,
      maxScore: 40,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.dast10: VizTestMeta(
      testId: TestIds.dast10,
      category: VizCategory.substance,
      maxScore: 10,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.cageAid: VizTestMeta(
      testId: TestIds.cageAid,
      category: VizCategory.substance,
      maxScore: 4,
      minScore: 0,
      higherIsBetter: false,
    ),
    TestIds.attention: VizTestMeta(
      testId: TestIds.attention,
      category: VizCategory.attention,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
    TestIds.goNoGo: VizTestMeta(
      testId: TestIds.goNoGo,
      category: VizCategory.inhibition,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
    TestIds.memory: VizTestMeta(
      testId: TestIds.memory,
      category: VizCategory.workingMemory,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
    TestIds.digitSpanBack: VizTestMeta(
      testId: TestIds.digitSpanBack,
      category: VizCategory.workingMemory,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
    TestIds.counting: VizTestMeta(
      testId: TestIds.counting,
      category: VizCategory.processing,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
    TestIds.middleFish: VizTestMeta(
      testId: TestIds.middleFish,
      category: VizCategory.other,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
    TestIds.twoTap: VizTestMeta(
      testId: TestIds.twoTap,
      category: VizCategory.other,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
    TestIds.luckyDoor: VizTestMeta(
      testId: TestIds.luckyDoor,
      category: VizCategory.other,
      maxScore: 100,
      minScore: 0,
      higherIsBetter: true,
      hasSeverityBand: false,
    ),
  };

  static VizTestMeta? metaFor(String testId) => byTestId[testId];

  static VizCategory categoryFor(String testId) =>
      metaFor(testId)?.category ?? VizCategory.other;

  /// Humanize stored severity keys (`moderately_severe` → `Moderately severe`).
  static String humanizeBand(String? band) {
    if (band == null || band.isEmpty) return '';
    return band
        .split('_')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }

  /// Short clinician-facing blurb for a stored severity band (not a diagnosis).
  static String? bandBlurb(String testId, String? band) {
    if (band == null || band.isEmpty) {
      if (metaFor(testId)?.rsesNoCutoffNote == true) {
        return 'No standard clinical cutoff (Rosenberg, 1965).';
      }
      return null;
    }
    final b = band.toLowerCase();
    switch (testId) {
      case TestIds.phq9:
        return switch (b) {
          'minimal' => 'Few/no depressive symptoms in this range.',
          'mild' => 'Mild depressive symptoms.',
          'moderate' => 'Moderate depressive symptoms.',
          'moderately_severe' => 'Moderately severe depressive symptoms.',
          'severe' => 'Severe depressive symptoms.',
          _ => null,
        };
      case TestIds.gad7:
        return switch (b) {
          'minimal' => 'Few/no anxiety symptoms.',
          'mild' => 'Mild anxiety symptoms.',
          'moderate' => 'Moderate anxiety symptoms.',
          'severe' => 'Severe anxiety symptoms.',
          _ => null,
        };
      case TestIds.pss:
        return switch (b) {
          'low' => 'Low perceived stress.',
          'moderate' => 'Moderate perceived stress.',
          'high' => 'High perceived stress.',
          _ => null,
        };
      case TestIds.k10:
        return switch (b) {
          'low' => 'Low psychological distress.',
          'mild' => 'Mild psychological distress.',
          'moderate' => 'Moderate psychological distress.',
          'severe' => 'Severe psychological distress.',
          _ => null,
        };
      case TestIds.ghq12:
        return switch (b) {
          'normal' => 'Below common case-finding cutoff.',
          'elevated_distress' => 'Elevated distress (case-finding range).',
          _ => null,
        };
      case TestIds.ghq28:
        return switch (b) {
          'normal' => 'Normal range on GHQ-28 Likert distress.',
          'mild' => 'Mild distress.',
          'moderate' => 'Moderate distress.',
          'severe' => 'Severe distress.',
          _ => null,
        };
      case TestIds.audit:
        return switch (b) {
          'low_risk' => 'Low-risk alcohol use.',
          'hazardous' => 'Hazardous alcohol use.',
          'harmful' => 'Harmful alcohol use.',
          'dependence' => 'Possible alcohol dependence.',
          _ => null,
        };
      case TestIds.dast10:
        return switch (b) {
          'none' => 'No reported drug-use problems.',
          'low' => 'Low level of problems.',
          'moderate' => 'Moderate level of problems.',
          'substantial' => 'Substantial level of problems.',
          'severe' => 'Severe level of problems.',
          _ => null,
        };
      case TestIds.srq20:
        return switch (b) {
          'below_cutoff' => 'Below common probable-case cutoff.',
          'probable_case' => 'At or above probable-case cutoff.',
          _ => null,
        };
      case TestIds.cageAid:
        return switch (b) {
          'negative_screen' => 'Negative screen.',
          'positive_screen' => 'Positive screen.',
          _ => null,
        };
      default:
        return null;
    }
  }

  /// Lower rank = clinically better for symptom scales that use bands.
  /// Returns null if band unknown.
  static int? bandRank(String testId, String band) {
    final b = band.toLowerCase();
    final ranks = switch (testId) {
      TestIds.phq9 => const {
          'minimal': 0,
          'mild': 1,
          'moderate': 2,
          'moderately_severe': 3,
          'severe': 4,
        },
      TestIds.gad7 => const {
          'minimal': 0,
          'mild': 1,
          'moderate': 2,
          'severe': 3,
        },
      TestIds.pss => const {'low': 0, 'moderate': 1, 'high': 2},
      TestIds.k10 => const {
          'low': 0,
          'mild': 1,
          'moderate': 2,
          'severe': 3,
        },
      TestIds.ghq12 => const {'normal': 0, 'elevated_distress': 1},
      TestIds.ghq28 => const {
          'normal': 0,
          'mild': 1,
          'moderate': 2,
          'severe': 3,
        },
      TestIds.audit => const {
          'low_risk': 0,
          'hazardous': 1,
          'harmful': 2,
          'dependence': 3,
        },
      TestIds.dast10 => const {
          'none': 0,
          'low': 1,
          'moderate': 2,
          'substantial': 3,
          'severe': 4,
        },
      TestIds.srq20 => const {'below_cutoff': 0, 'probable_case': 1},
      TestIds.cageAid => const {'negative_screen': 0, 'positive_screen': 1},
      _ => null,
    };
    return ranks?[b];
  }
}
