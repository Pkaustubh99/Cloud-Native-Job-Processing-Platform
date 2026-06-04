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

class SessionTestsScreen extends StatelessWidget {
  const SessionTestsScreen({super.key, required this.session});

  final KioskSession session;

  @override
  Widget build(BuildContext context) {
    final sessions = SessionRepository();

    return Scaffold(
      appBar: AppBar(title: Text('Tests • ${session.id.substring(0, 8)}')),
      body: StreamBuilder<Set<String>>(
        stream: sessions.watchCompletedTestIds(session.id),
        builder: (context, snap) {
          final completed = snap.data ?? <String>{};
          return ListView.builder(
            itemCount: session.testIds.length,
            itemBuilder: (context, i) {
              final testId = session.testIds[i];
              final done = completed.contains(testId);
              return ListTile(
                title: Text(TestIds.displayName(testId)),
                subtitle: Text(done ? 'Completed' : 'Not completed'),
                leading: Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? Colors.green : null,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SessionTestMetricsScreen(
                      sessionId: session.id,
                      testId: testId,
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
}

class SessionTestMetricsScreen extends StatelessWidget {
  const SessionTestMetricsScreen({
    super.key,
    required this.sessionId,
    required this.testId,
  });

  final String sessionId;
  final String testId;

  @override
  Widget build(BuildContext context) {
    final sessions = SessionRepository();

    return Scaffold(
      appBar: AppBar(title: Text(TestIds.displayName(testId))),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: sessions.getMetricsForSessionTest(
          sessionId: sessionId,
          testId: testId,
        ),
        builder: (context, snap) {
          if (!snap.hasData && snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final metrics = snap.data;
          if (metrics == null) {
            return const Center(child: Text('No metrics found for this test.'));
          }
          return MetricsPanel(
            testId: testId,
            rawMetrics: metrics,
            showAll: true,
          );
        },
      ),
    );
  }
}
