import '../gen_l10n/kiosk_localizations.dart';
import 'likert_options.dart';

/// Locale-aware metric value formatting for dashboards.
abstract final class MetricDisplay {
  static String formatValue(
    KioskLocalizations l10n,
    String key,
    dynamic value,
  ) {
    if (value == null) return '—';

    if (key.endsWith('totalDurationMs') || key.endsWith('responseTimeMs')) {
      if (value is num) {
        if (value >= 1000) {
          return '${(value / 1000).toStringAsFixed(1)} s';
        }
        return '${value.round()} ms';
      }
    }

    if (key.endsWith('severityBand') && value is String) {
      return value.replaceAll('_', ' ');
    }

    if (key.endsWith('_value') && value is int && value >= 0 && value <= 3) {
      return '$value — ${LikertOptions.labelForValue(l10n, value)}';
    }

    return value.toString();
  }
}
