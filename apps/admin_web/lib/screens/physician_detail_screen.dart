import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_ui/kiosk_ui.dart';

import 'physician_participants_tab.dart';

class PhysicianDetailScreen extends StatefulWidget {
  const PhysicianDetailScreen({
    super.key,
    required this.client,
    required this.physician,
  });

  final Client client;
  final Physician physician;

  @override
  State<PhysicianDetailScreen> createState() => _PhysicianDetailScreenState();
}

class _PhysicianDetailScreenState extends State<PhysicianDetailScreen> {
  late Map<String, bool> _visibility;

  @override
  void initState() {
    super.initState();
    _visibility = Map.from(widget.physician.metricVisibility);
    for (final key in MetricRegistry.allKeys()) {
      _visibility.putIfAbsent(key, () => true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = PhysicianRepository();

    return StreamBuilder<Physician?>(
      stream: repo.watchById(widget.physician.id),
      builder: (context, snap) {
        final physician = snap.data ?? widget.physician;
        final enabledTests = physician.enabledTestIds
            .where(TestIds.isActive)
            .toList();

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(physician.displayName),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Metric visibility'),
                  Tab(text: 'Participants'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                ListView(
                  children: [
                    const ListTile(
                      title: Text('Session tests (physician can enable)'),
                      subtitle: Text(
                        'Apply a bucket or toggle tests below. '
                        'Changes sync to the physician dashboard and Android kiosk.',
                      ),
                    ),
                    TestBucketApplySection(
                      clientId: widget.client.id,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                      onApply: (testIds) async {
                        await repo.updateEnabledTests(
                          physicianId: physician.id,
                          testIds: testIds,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Session tests updated from bucket'),
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(),
                    const ListTile(
                      title: Text('Or choose tests individually'),
                    ),
                    for (final id in TestIds.activeForSessions)
                      CheckboxListTile(
                        title: Text(TestIds.displayName(id)),
                        value: enabledTests.contains(id),
                        onChanged: (v) async {
                          final next = List<String>.from(enabledTests);
                          if (v == true) {
                            next.add(id);
                          } else {
                            next.remove(id);
                          }
                          await repo.updateEnabledTests(
                            physicianId: physician.id,
                            testIds: next,
                          );
                        },
                      ),
                    const ListTile(
                      title: Text('ASRM'),
                      subtitle: Text('Inactive — coming later'),
                      enabled: false,
                    ),
                    const Divider(),
                    const ListTile(
                      title: Text('Metric visibility for physician dashboard'),
                    ),
                    for (final key in MetricRegistry.allKeys())
                      SwitchListTile(
                        title: Text(MetricRegistry.displayLabel(key)),
                        subtitle: Text(
                          key,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        value: _visibility[key] ?? true,
                        onChanged: (v) async {
                          setState(() => _visibility[key] = v);
                          await repo.updateMetricVisibility(
                            physicianId: physician.id,
                            visibility: _visibility,
                          );
                        },
                      ),
                  ],
                ),
                PhysicianParticipantsTab(
                  client: widget.client,
                  physician: physician,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
