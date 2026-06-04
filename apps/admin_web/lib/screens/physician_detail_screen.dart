import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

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
  late List<String> _enabledTests;

  @override
  void initState() {
    super.initState();
    _visibility = Map.from(widget.physician.metricVisibility);
    _enabledTests = List.from(widget.physician.enabledTestIds);
    for (final key in MetricRegistry.allKeys()) {
      _visibility.putIfAbsent(key, () => true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = PhysicianRepository();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.physician.displayName),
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
                  subtitle: Text('ASRM is stubbed and inactive'),
                ),
                for (final id in TestIds.all)
                  CheckboxListTile(
                    title: Text(TestIds.displayName(id)),
                    subtitle: Text(
                      TestIds.isActive(id) ? 'Active' : 'Inactive stub',
                    ),
                    value: _enabledTests.contains(id),
                    onChanged: TestIds.isActive(id)
                        ? (v) async {
                            setState(() {
                              if (v == true) {
                                _enabledTests.add(id);
                              } else {
                                _enabledTests.remove(id);
                              }
                            });
                            await repo.updateEnabledTests(
                              physicianId: widget.physician.id,
                              testIds: _enabledTests
                                  .where(TestIds.isActive)
                                  .toList(),
                            );
                          }
                        : null,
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
                        physicianId: widget.physician.id,
                        visibility: _visibility,
                      );
                    },
                  ),
              ],
            ),
            PhysicianParticipantsTab(
              client: widget.client,
              physician: widget.physician,
            ),
          ],
        ),
      ),
    );
  }
}
