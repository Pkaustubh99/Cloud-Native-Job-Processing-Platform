import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'visualisations_panel.dart';

class VizByDateView extends StatelessWidget {
  const VizByDateView({super.key, required this.dataset});

  final VizDataset dataset;

  @override
  Widget build(BuildContext context) {
    final groups = dataset.byDateGroups;
    final theme = Theme.of(context);

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: groups.length + 1,
      itemBuilder: (context, index) {
        if (index == groups.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              'Bands follow published instrument cutoffs and support clinical '
              'conversation; they are not a diagnosis. RSES has no standard '
              'clinical cutoff (Rosenberg, 1965).',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        final group = groups[index];
        final n = groups.length - index;
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${vizFormatDate(group.at)} — Session $n',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final point in group.points) ...[
                Text(
                  VizScoreExtract.formatScoreLine(point),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (VizCatalog.bandBlurb(point.testId, point.band) != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2, bottom: 4),
                    child: Text(
                      VizCatalog.bandBlurb(point.testId, point.band)!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 6),
              ],
            ],
          ),
        );
      },
    );
  }
}
