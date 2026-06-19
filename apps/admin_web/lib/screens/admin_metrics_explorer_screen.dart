import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_ui/kiosk_ui.dart';

/// Admin view of participant metrics (unfiltered). Participants are client-scoped.
class AdminMetricsExplorerScreen extends StatefulWidget {
  const AdminMetricsExplorerScreen({
    super.key,
    required this.client,
    required this.physician,
  });

  final Client client;
  final Physician physician;

  @override
  State<AdminMetricsExplorerScreen> createState() =>
      _AdminMetricsExplorerScreenState();
}

class _AdminMetricsExplorerScreenState
    extends State<AdminMetricsExplorerScreen> {
  String _testId = TestIds.phq9;
  String? _participantId;
  String? _sessionId;
  Map<String, dynamic>? _metrics;

  Widget _buildMetricsPane() {
    if (_participantId == null) {
      return const Center(child: Text('Select a participant'));
    }
    if (_sessionId == null) {
      return const Center(child: Text('Select a session'));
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
      testId: _testId,
      rawMetrics: _metrics!,
      showAll: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final participants = ParticipantRepository();
    final sessions = SessionRepository();

    return Row(
      children: [
        SizedBox(
          width: 280,
          child: Column(
            children: [
              Expanded(
                child: StreamBuilder<List<Participant>>(
                  stream: participants.watchByClient(widget.client.id),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final list = snap.data!;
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
                      clientId: widget.client.id,
                      participantId: _participantId!,
                    ),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const LinearProgressIndicator();
                      }
                      final sessionList = snap.data!;
                      if (sessionList.isEmpty) {
                        return const Text('No sessions for this participant.');
                      }
                      final selected = sessionList.any((s) => s.id == _sessionId)
                          ? _sessionId
                          : sessionList.first.id;
                      if (_sessionId != selected) {
                        WidgetsBinding.instance.addPostFrameCallback((_) async {
                          if (!mounted) return;
                          setState(() => _sessionId = selected);
                          await _loadMetrics(sessions, selected!);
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
                        onChanged: (value) async {
                          if (value == null) return;
                          setState(() => _sessionId = value);
                          await _loadMetrics(sessions, value);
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: DropdownButtonFormField<String>(
                  initialValue: _testId,
                  decoration: const InputDecoration(
                    labelText: 'Test',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  isExpanded: true,
                  items: TestIds.activeForSessions
                      .map(
                        (id) => DropdownMenuItem(
                          value: id,
                          child: Text(TestIds.displayName(id)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() {
                      _testId = v;
                      _metrics = null;
                    });
                    if (_sessionId != null) {
                      await _loadMetrics(sessions, _sessionId!);
                    }
                  },
                ),
              ),
              Expanded(child: _buildMetricsPane()),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _loadMetrics(SessionRepository sessions, String sessionId) async {
    final m = await sessions.getMetricsForSessionTest(
      sessionId: sessionId,
      testId: _testId,
    );
    if (!mounted) return;
    setState(() {
      _sessionId = sessionId;
      _metrics = m;
    });
  }

  String _sessionLabel(KioskSession session) {
    final startedAt = session.startedAt;
    final tests = session.testIds.map(TestIds.displayName).join(', ');
    if (startedAt == null) {
      return '${session.id} • $tests';
    }
    return '${startedAt.toLocal()} • $tests';
  }
}
