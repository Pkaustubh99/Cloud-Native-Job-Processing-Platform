import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_ui/kiosk_ui.dart';

class PhysicianDashboardScreen extends StatefulWidget {
  const PhysicianDashboardScreen({
    super.key,
    required this.physician,
    required this.onSignOut,
    required this.onUpdateTests,
  });

  final Physician physician;
  final Future<void> Function() onSignOut;
  final Future<void> Function(List<String> testIds) onUpdateTests;

  @override
  State<PhysicianDashboardScreen> createState() =>
      _PhysicianDashboardScreenState();
}

class _PhysicianDashboardScreenState extends State<PhysicianDashboardScreen> {
  late String _testId;
  late List<String> _enabledTests;
  String? _participantId;
  String? _sessionId;
  Map<String, dynamic>? _metrics;
  var _loadingMetrics = false;
  String? _metricsError;

  @override
  void initState() {
    super.initState();
    _enabledTests = widget.physician.enabledTestIds
        .where(TestIds.isActive)
        .toList();
    _testId = _enabledTests.isNotEmpty
        ? _enabledTests.first
        : TestIds.phq9;
  }

  @override
  Widget build(BuildContext context) {
    final participants = ParticipantRepository();
    final sessions = SessionRepository();
    final clientId = widget.physician.clientId;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.physician.displayName),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Session tests',
            onPressed: _showTestSettings,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onSignOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showRegisterParticipantDialog(
          context,
          clientId: clientId,
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Add participant'),
      ),
      body: Row(
        children: [
          SizedBox(
            width: 320,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: DropdownButtonFormField<String>(
                    initialValue: _enabledTests.contains(_testId)
                        ? _testId
                        : _enabledTests.firstOrNull,
                    decoration: const InputDecoration(
                      labelText: 'Test',
                      border: OutlineInputBorder(),
                    ),
                    items: _enabledTests
                        .map(
                          (id) => DropdownMenuItem(
                            value: id,
                            child: Text(TestIds.displayName(id)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _testId = v;
                        _sessionId = null;
                        _metrics = null;
                        _metricsError = null;
                      });
                      final sessionId = _sessionId;
                      if (sessionId != null) {
                        _loadMetrics(sessions, sessionId);
                      }
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'Participants (all at your organization)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<Participant>>(
                    stream: participants.watchByClient(clientId),
                    builder: (context, snap) {
                      if (snap.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              'Error loading participants:\n${snap.error}',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      if (!snap.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      final list = snap.data!;
                      if (list.isEmpty) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              'No participants registered.\n'
                              'Tap “Add participant” to register IDs '
                              'before kiosk use.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final p = list[i];
                          return ListTile(
                            selected: p.id == _participantId,
                            title: Text(p.id),
                            onTap: () => setState(() {
                              _participantId = p.id;
                              _sessionId = null;
                              _metrics = null;
                              _metricsError = null;
                            }),
                          );
                        },
                      );
                    },
                  ),
                ),
                if (_participantId != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: StreamBuilder<List<KioskSession>>(
                      stream: sessions.watchSessionsForParticipant(
                        clientId: clientId,
                        participantId: _participantId!,
                        physicianId: widget.physician.id,
                      ),
                      builder: (context, snap) {
                        if (!snap.hasData) {
                          return const LinearProgressIndicator();
                        }
                        final sessionList = snap.data!;
                        if (sessionList.isEmpty) {
                          return const Text(
                            'No sessions for this participant yet.',
                          );
                        }
                        final selected = sessionList.any(
                          (s) => s.id == _sessionId,
                        )
                            ? _sessionId
                            : sessionList.first.id;
                        if (_sessionId != selected) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            setState(() => _sessionId = selected);
                            _loadMetrics(sessions, selected!);
                          });
                        }
                        return DropdownButtonFormField<String>(
                          initialValue: selected,
                          decoration: const InputDecoration(
                            labelText: 'Session',
                            border: OutlineInputBorder(),
                          ),
                          items: sessionList
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(_sessionLabel(s)),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _sessionId = value);
                            _loadMetrics(sessions, value);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _buildMetricsPane()),
        ],
      ),
    );
  }

  Widget _buildMetricsPane() {
    if (_participantId == null) {
      return const Center(
        child: Text('Select a participant to view sessions'),
      );
    }
    if (_sessionId == null) {
      return const Center(
        child: Text('Select a session'),
      );
    }
    if (_loadingMetrics) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_metricsError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_metricsError!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_metrics == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No ${TestIds.displayName(_testId)} results for $_participantId yet.\n'
            'This session does not include that test yet.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return MetricsPanel(
      testId: _testId,
      rawMetrics: _metrics!,
      metricVisibility: widget.physician.metricVisibility,
    );
  }

  Future<void> _loadMetrics(SessionRepository sessions, String sessionId) async {
    setState(() {
      _metrics = null;
      _metricsError = null;
      _loadingMetrics = true;
    });
    try {
      final m = await sessions.getMetricsForSessionTest(
        sessionId: sessionId,
        testId: _testId,
      );
      if (mounted) {
        setState(() {
          _sessionId = sessionId;
          _metrics = m;
          _loadingMetrics = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _metricsError = e.toString();
          _loadingMetrics = false;
        });
      }
    }
  }

  String _sessionLabel(KioskSession session) {
    final startedAt = session.startedAt;
    final tests = session.testIds.map(TestIds.displayName).join(', ');
    if (startedAt == null) {
      return '${session.id} • $tests';
    }
    return '${startedAt.toLocal()} • $tests';
  }

  Future<void> _showTestSettings() async {
    final selected = List<String>.from(_enabledTests);
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tests for kiosk session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final id in TestIds.activeForSessions)
                CheckboxListTile(
                  title: Text(TestIds.displayName(id)),
                  value: selected.contains(id),
                  onChanged: (v) {
                    setDialogState(() {
                      if (v == true) {
                        selected.add(id);
                      } else {
                        selected.remove(id);
                      }
                    });
                  },
                ),
              const ListTile(
                title: Text('ASRM'),
                subtitle: Text('Inactive — coming later'),
                enabled: false,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selected.isEmpty
                  ? null
                  : () async {
                      Navigator.pop(ctx);
                      setState(() => _enabledTests = List.from(selected));
                      await widget.onUpdateTests(selected);
                    },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<E> on List<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
