import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_ui/kiosk_ui.dart';

import '../widgets/federated_prediction_card.dart';

/// Federated ML server base URL. Point this at the running FastAPI server
/// (e.g. the IIT-K server). No trailing slash.
const String kFederatedServerBaseUrl = 'http://127.0.0.1:8000';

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

class _PhysicianDashboardScreenState extends State<PhysicianDashboardScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String? _participantId;
  String? _sessionId;
  List<String> _sessionTestIds = [];
  String? _testId;
  Map<String, dynamic>? _metrics;
  var _loadingMetrics = false;
  String? _metricsError;
  var _profileBusy = false;
  String _sessionNote = '';
  late final TabController _tabController;

  List<String> get _enabledTests => widget.physician.enabledTestIds
      .where(TestIds.isActive)
      .toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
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
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 300,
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search name or phone…',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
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
                      final list = ParticipantRepository.filterByQuery(
                        snap.data!,
                        _searchQuery,
                      );
                      if (list.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              _searchQuery.isEmpty
                                  ? 'No participants yet.\n'
                                      'They appear after kiosk registration.'
                                  : 'No matches for "$_searchQuery".',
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
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _participantId == null
                ? const Center(child: Text('Select a participant'))
                : _buildParticipantDetail(sessions, clientId),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantDetail(
    SessionRepository sessions,
    String clientId,
  ) {
    return StreamBuilder<List<Participant>>(
      stream: ParticipantRepository().watchByClient(clientId),
      builder: (context, snap) {
        final participant = snap.data
            ?.where((p) => p.id == _participantId)
            .firstOrNull;

        if (participant == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Profile'),
                Tab(text: 'Sessions'),
                Tab(text: 'Prediction'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  ParticipantProfilePanel(
                    participant: participant,
                    busy: _profileBusy,
                    onOptOutResearch: () => _optOutResearch(participant),
                    onResetPassword: () => _resetPassword(participant),
                  ),
                  _buildSessionsTab(sessions, clientId, participant),
                  SingleChildScrollView(
                    child: FederatedPredictionCard(
                      participant: participant,
                      serverBaseUrl: kFederatedServerBaseUrl,
                      // TODO(kaustubh): pass real PHQ-9/GAD-7/MMSE totals from
                      // this participant's latest session results.
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSessionsTab(
    SessionRepository sessions,
    String clientId,
    Participant participant,
  ) {
    return StreamBuilder<List<KioskSession>>(
      stream: sessions.watchSessionsForParticipant(
        clientId: clientId,
        participantId: participant.id,
        physicianId: widget.physician.id,
      ),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final sessionList = snap.data!;
        if (sessionList.isEmpty) {
          return const Center(
            child: Text('No sessions yet'),
          );
        }

        _autoSelectSessionIfNeeded(sessionList, sessions);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 200,
              child: ListView.builder(
                itemCount: sessionList.length,
                itemBuilder: (context, i) {
                  final session = sessionList[i];
                  return ListTile(
                    dense: true,
                    selected: session.id == _sessionId,
                    title: Text('Session ${sessionList.length - i}'),
                    subtitle: session.note.isNotEmpty
                        ? Text(
                            session.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    onTap: () => _selectSession(session, sessions),
                  );
                },
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: _buildSessionDetail(sessions)),
          ],
        );
      },
    );
  }

  Widget _buildSessionDetail(SessionRepository sessions) {
    if (_sessionId == null) {
      return const Center(child: Text('Select a session'));
    }
    if (_sessionTestIds.isEmpty) {
      return const Center(
        child: Text('This session has no tests configured'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: SessionNoteEditor(
            key: ValueKey(_sessionId),
            sessionId: _sessionId!,
            initialNote: _sessionNote,
            onSaved: (note) => setState(() => _sessionNote = note),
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
      _sessionNote = '';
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
      _sessionNote = session.note;
    });

    if (testId != null) {
      _loadMetrics(sessions, session.id, testId);
    }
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
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No results for this session yet.',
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

  Future<void> _optOutResearch(Participant participant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Opt out of research?'),
        content: Text(
          'Record that ${participant.label} has opted out of the '
          'research programme. This does not affect their care.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Opt out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _profileBusy = true);
    try {
      await ParticipantRepository().optOutOfResearch(
        participantId: participant.id,
        clientId: widget.physician.clientId,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Research opt-out recorded')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _profileBusy = false);
    }
  }

  Future<void> _resetPassword(Participant participant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset password?'),
        content: Text(
          'Reset MindCheck login password for ${participant.label} '
          'to their phone number (${participant.id})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _profileBusy = true);
    try {
      await ParticipantRepository().resetParticipantPassword(
        participantId: participant.id,
        clientId: widget.physician.clientId,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset to phone number')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _profileBusy = false);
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
