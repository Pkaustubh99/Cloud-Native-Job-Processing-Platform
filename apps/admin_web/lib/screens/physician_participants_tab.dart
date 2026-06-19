import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_ui/kiosk_ui.dart';

class PhysicianParticipantsTab extends StatelessWidget {
  const PhysicianParticipantsTab({
    super.key,
    required this.client,
    required this.physician,
  });

  final Client client;
  final Physician physician;

  @override
  Widget build(BuildContext context) {
    final sessions = SessionRepository();

    return StreamBuilder<List<KioskSession>>(
      stream: sessions.watchSessionsForPhysician(physician.id),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final participantIds = snap.data!
            .map((s) => s.participantId)
            .toSet()
            .toList()
          ..sort();
        if (participantIds.isEmpty) {
          return const Center(
            child: Text(
              'No participant sessions yet.\n'
              'Run at least one session from the Android app.',
              textAlign: TextAlign.center,
            ),
          );
        }
        return ListView.builder(
          itemCount: participantIds.length,
          itemBuilder: (context, i) {
            final participantId = participantIds[i];
            return ListTile(
              title: Text(participantId),
              subtitle: const Text('Tap to view sessions'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ParticipantSessionsScreen(
                    client: client,
                    physician: physician,
                    participantId: participantId,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class ParticipantSessionsScreen extends StatelessWidget {
  const ParticipantSessionsScreen({
    super.key,
    required this.client,
    required this.physician,
    required this.participantId,
  });

  final Client client;
  final Physician physician;
  final String participantId;

  @override
  Widget build(BuildContext context) {
    final sessions = SessionRepository();

    return Scaffold(
      appBar: AppBar(title: Text('Participant $participantId')),
      body: StreamBuilder<List<KioskSession>>(
        stream: sessions.watchSessionsForParticipant(
          clientId: client.id,
          participantId: participantId,
          physicianId: physician.id,
        ),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final sessionList = snap.data!;
          if (sessionList.isEmpty) {
            return const Center(child: Text('No sessions found.'));
          }

          return ListView.builder(
            itemCount: sessionList.length,
            itemBuilder: (context, i) {
              final session = sessionList[i];
              final sessionNumber = i + 1;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text('Session $sessionNumber'),
                  subtitle: StreamBuilder<Set<String>>(
                    stream: sessions.watchCompletedTestIds(session.id),
                    builder: (context, resultSnap) {
                      final completed = resultSnap.data?.length ?? 0;
                      final total = session.testIds.length;
                      final pct = total == 0 ? 0 : ((completed / total) * 100).round();
                      final testsTaken = session.testIds.map(TestIds.displayName).join(', ');
                      return Text(
                        '${_dateLabel(session.startedAt)}\n'
                        'Completion: $completed/$total ($pct%)\n'
                        'Tests: $testsTaken',
                      );
                    },
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SessionTestsScreen(session: session),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _dateLabel(DateTime? dateTime) {
    if (dateTime == null) return 'Date: -';
    final local = dateTime.toLocal();
    return 'Date: ${local.year}-${_two(local.month)}-${_two(local.day)} '
        '${_two(local.hour)}:${_two(local.minute)}';
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}

class SessionTestsScreen extends StatefulWidget {
  const SessionTestsScreen({super.key, required this.session});

  final KioskSession session;

  @override
  State<SessionTestsScreen> createState() => _SessionTestsScreenState();
}

class _SessionTestsScreenState extends State<SessionTestsScreen> {
  String? _testId;
  Map<String, dynamic>? _metrics;
  var _loadingMetrics = false;
  String? _metricsError;

  List<String> get _testIds =>
      widget.session.testIds.where(TestIds.isActive).toList();

  @override
  void initState() {
    super.initState();
    if (_testIds.isNotEmpty) {
      _testId = _testIds.first;
      _loadMetrics(_testId!);
    }
  }

  Future<void> _loadMetrics(String testId) async {
    setState(() {
      _loadingMetrics = true;
      _metricsError = null;
      _metrics = null;
    });
    try {
      final metrics = await SessionRepository().getMetricsForSessionTest(
        sessionId: widget.session.id,
        testId: testId,
      );
      if (!mounted) return;
      setState(() {
        _testId = testId;
        _metrics = metrics;
        _loadingMetrics = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _metricsError = e.toString();
        _loadingMetrics = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_testIds.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Session ${widget.session.id.substring(0, 8)}')),
        body: const Center(child: Text('This session has no tests configured.')),
      );
    }

    final selectedTestId =
        _testIds.contains(_testId) ? _testId! : _testIds.first;

    return Scaffold(
      appBar: AppBar(title: Text('Session ${widget.session.id.substring(0, 8)}')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DropdownButtonFormField<String>(
              key: ValueKey(selectedTestId),
              initialValue: selectedTestId,
              decoration: const InputDecoration(
                labelText: 'Test',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              isExpanded: true,
              items: _testIds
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
                if (value == null) return;
                _loadMetrics(value);
              },
            ),
          ),
          Expanded(child: _buildMetricsContent(selectedTestId)),
        ],
      ),
    );
  }

  Widget _buildMetricsContent(String testId) {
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
        child: Text(
          'No results for this session yet.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return MetricsPanel(
      testId: testId,
      rawMetrics: _metrics!,
      showAll: true,
    );
  }
}
