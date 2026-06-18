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
  String? _participantId;
  String? _sessionId;
  List<String> _sessionTestIds = [];
  String? _testId;
  Map<String, dynamic>? _metrics;
  var _loadingMetrics = false;
  String? _metricsError;

  List<String> get _enabledTests => widget.physician.enabledTestIds
      .where(TestIds.isActive)
      .toList();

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
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: Text(
                    'Participants',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: StreamBuilder<List<Participant>>(
                    stream: participants.watchByClient(clientId),
                    builder: (context, snap) {
                      if (snap.hasError) {
                        return const Center(
                          child: Text('Error loading participants'),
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
                              'No participants yet.\n'
                              'They appear here after their first kiosk session.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final p = list[i];
                          return ParticipantListTile(
                            participant: p,
                            clientId: clientId,
                            selected: p.id == _participantId,
                            onTap: () => _selectParticipant(p),
                            onDeleted: () {
                              if (_participantId == p.id) {
                                setState(() {
                                  _participantId = null;
                                  _sessionId = null;
                                  _sessionTestIds = [];
                                  _testId = null;
                                  _metrics = null;
                                });
                              }
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
                if (_participantId != null) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Text(
                      'Sessions',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: StreamBuilder<List<KioskSession>>(
                      stream: sessions.watchSessionsForParticipant(
                        clientId: clientId,
                        participantId: _participantId!,
                        physicianId: widget.physician.id,
                      ),
                      builder: (context, snap) {
                        if (!snap.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final sessionList = snap.data!;
                        if (sessionList.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                'No sessions yet',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }

                        _autoSelectSessionIfNeeded(sessionList, sessions);

                        return ListView.builder(
                          itemCount: sessionList.length,
                          itemBuilder: (context, i) {
                            final session = sessionList[i];
                            return ListTile(
                              dense: true,
                              selected: session.id == _sessionId,
                              title: Text('Session ${i + 1}'),
                              onTap: () => _selectSession(session, sessions),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: _buildMainPanel(sessions)),
        ],
      ),
    );
  }

  void _autoSelectSessionIfNeeded(
    List<KioskSession> sessionList,
    SessionRepository sessions,
  ) {
    if (sessionList.any((s) => s.id == _sessionId)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || sessionList.isEmpty) return;
      _selectSession(sessionList.first, sessions);
    });
  }

  void _selectParticipant(Participant participant) {
    setState(() {
      _participantId = participant.id;
      _sessionId = null;
      _sessionTestIds = [];
      _testId = null;
      _metrics = null;
      _metricsError = null;
    });
  }

  void _selectSession(KioskSession session, SessionRepository sessions) {
    final tests = session.testIds.where(TestIds.isActive).toList();
    final testId = tests.contains(_testId)
        ? _testId!
        : (tests.isNotEmpty ? tests.first : null);

    setState(() {
      _sessionId = session.id;
      _sessionTestIds = tests;
      _testId = testId;
      _metrics = null;
      _metricsError = null;
    });

    if (testId != null) {
      _loadMetrics(sessions, session.id, testId);
    }
  }

  Widget _buildMainPanel(SessionRepository sessions) {
    if (_participantId == null) {
      return const Center(child: Text('Select a participant'));
    }
    if (_sessionId == null) {
      return const Center(child: Text('Select a session'));
    }
    if (_sessionTestIds.isEmpty) {
      return const Center(
        child: Text('This session has no tests configured'),
      );
    }

    return StreamBuilder<List<Participant>>(
      stream: ParticipantRepository().watchByClient(widget.physician.clientId),
      builder: (context, snap) {
        final participant = snap.data
            ?.where((p) => p.id == _participantId)
            .firstOrNull;
        final header = participant == null
            ? 'Participant: $_participantId'
            : 'Participant: ${participant.label}';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                header,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DropdownButtonFormField<String>(
                key: ValueKey('$_sessionId-$_testId'),
                initialValue: _sessionTestIds.contains(_testId)
                    ? _testId
                    : _sessionTestIds.first,
                decoration: const InputDecoration(
                  labelText: 'Test',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                isExpanded: true,
                items: _sessionTestIds
                    .map(
                      (id) => DropdownMenuItem(
                        value: id,
                        child: Text(
                          TestIds.displayName(id),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null || _sessionId == null) return;
                  setState(() => _testId = value);
                  _loadMetrics(sessions, _sessionId!, value);
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildMetricsContent()),
          ],
        );
      },
    );
  }

  Widget _buildMetricsContent() {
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
      final testName = _testId == null
          ? 'this test'
          : TestIds.displayName(_testId!);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No $testName results for this session yet.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return MetricsPanel(
      testId: _testId!,
      rawMetrics: _metrics!,
      metricVisibility: widget.physician.metricVisibility,
    );
  }

  Future<void> _loadMetrics(
    SessionRepository sessions,
    String sessionId,
    String testId,
  ) async {
    setState(() {
      _metrics = null;
      _metricsError = null;
      _loadingMetrics = true;
    });
    try {
      final m = await sessions.getMetricsForSessionTest(
        sessionId: sessionId,
        testId: testId,
      );
      if (mounted) {
        setState(() {
          _sessionId = sessionId;
          _testId = testId;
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

  Future<void> _showTestSettings() async {
    final selected = List<String>.from(_enabledTests);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tests for kiosk session'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TestBucketApplySection(
                    clientId: widget.physician.clientId,
                    onApply: (testIds) {
                      setDialogState(() {
                        selected
                          ..clear()
                          ..addAll(testIds);
                      });
                    },
                  ),
                  const Divider(height: 24),
                  Text(
                    'Or choose tests individually',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  for (final id in TestIds.activeForSessions)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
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
                    contentPadding: EdgeInsets.zero,
                    title: Text('ASRM'),
                    subtitle: Text('Inactive — coming later'),
                    enabled: false,
                  ),
                ],
              ),
            ),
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
                      try {
                        await widget.onUpdateTests(
                          TestIds.normalizeEnabledTestIds(selected),
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Session tests saved'),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Could not save tests: $e'),
                          ),
                        );
                      }
                    },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
