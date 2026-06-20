import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_l10n/gen_l10n/kiosk_localizations.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_test_runner/kiosk_test_runner.dart';
import 'package:kiosk_tests/kiosk_tests.dart';

enum _Step { locale, participantId, running, done }

class SessionFlowScreen extends StatefulWidget {
  const SessionFlowScreen({
    super.key,
    required this.physician,
    required this.onSignOut,
  });

  final Physician physician;
  final Future<void> Function() onSignOut;

  @override
  State<SessionFlowScreen> createState() => _SessionFlowScreenState();
}

class _SessionFlowScreenState extends State<SessionFlowScreen> {
  _Step _step = _Step.locale;
  Locale _locale = const Locale('en');
  final _participantController = TextEditingController();
  var _busy = false;
  String? _error;
  String? _pendingTestSummary;
  var _loadingPendingTests = false;
  late Physician _physician;

  @override
  void initState() {
    super.initState();
    _physician = widget.physician;
  }

  @override
  void didUpdateWidget(SessionFlowScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_step == _Step.running) return;

    _physician = widget.physician;
    if (!listEquals(
      _physician.enabledTestIds,
      oldWidget.physician.enabledTestIds,
    )) {
      setState(() => _applyPendingTestSummary(_physician.enabledTestIds));
    }
  }

  void _applyPendingTestSummary(List<String> configuredTestIds) {
    final runnableTestIds =
        TestRegistry.resolveRunnableIds(configuredTestIds);
    _pendingTestSummary = runnableTestIds.isEmpty
        ? 'none configured'
        : runnableTestIds.map(TestIds.displayName).join(', ');
  }

  void _enterParticipantStep() {
    setState(() {
      _step = _Step.participantId;
      _error = null;
    });
    _refreshSessionTests();
  }

  /// Loads the latest enabled tests from Firestore (server) for display and
  /// session start. Also picks up live changes pushed via [widget.physician].
  Future<void> _refreshSessionTests() async {
    setState(() {
      _loadingPendingTests = true;
      _error = null;
    });

    try {
      final physicians = PhysicianRepository();
      final fresh = await physicians.getByIdFromServer(_physician.id);
      if (!mounted) return;

      if (fresh != null) {
        _physician = fresh;
      }
      if (mounted) {
        setState(() => _applyPendingTestSummary(_physician.enabledTestIds));
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loadingPendingTests = false);
    }
  }

  KioskLocalizations get _l10n {
    if (_step == _Step.locale) {
      return lookupKioskLocalizations(const Locale('en'));
    }
    return lookupKioskLocalizations(_locale);
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = _buildScaffold(_l10n);

    if (_step == _Step.locale) {
      return scaffold;
    }

    return Localizations.override(
      context: context,
      locale: _locale,
      child: scaffold,
    );
  }

  Widget _buildScaffold(KioskLocalizations l10n) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: widget.onSignOut,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: switch (_step) {
                _Step.locale => _buildLocaleStep(l10n),
                _Step.participantId => _buildParticipantStep(l10n),
                _Step.running => Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(l10n.runningTests),
                    ],
                  ),
                _Step.done => Column(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.sessionComplete,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: () {
                          _participantController.clear();
                          _enterParticipantStep();
                        },
                        child: Text(l10n.continueLabel),
                      ),
                    ],
                  ),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocaleStep(KioskLocalizations l10n) {
    return Column(
      children: [
        Text(
          l10n.selectLanguage,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 24),
        FilledButton.tonal(
          onPressed: () {
            setState(() => _locale = const Locale('en'));
            _enterParticipantStep();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.languageEnglish),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: () {
            setState(() => _locale = const Locale('hi'));
            _enterParticipantStep();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.languageHindi),
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantStep(KioskLocalizations l10n) {
    return Column(
      children: [
        Text(
          l10n.enterParticipantId,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        if (_loadingPendingTests) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ] else if (_pendingTestSummary != null) ...[
          const SizedBox(height: 12),
          Text(
            'Tests for this session: $_pendingTestSummary',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 24),
        TextField(
          controller: _participantController,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          enabled: !_busy,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : _startSession,
          child: _busy
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.continueLabel),
        ),
        TextButton(
          onPressed: _loadingPendingTests ? null : _refreshSessionTests,
          child: const Text('Refresh tests'),
        ),
        TextButton(
          onPressed: () => setState(() => _step = _Step.locale),
          child: Text(l10n.selectLanguage),
        ),
      ],
    );
  }

  Future<void> _startSession() async {
    final participantId = _participantController.text.trim();
    if (participantId.isEmpty) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final physicians = PhysicianRepository();
      final fresh = await physicians.getByIdFromServer(_physician.id);
      if (!mounted) return;

      if (fresh != null) {
        _physician = fresh;
        _applyPendingTestSummary(_physician.enabledTestIds);
      }

      final configuredTestIds = _physician.enabledTestIds;
      final runnableTestIds =
          TestRegistry.resolveRunnableIds(configuredTestIds);
      if (runnableTestIds.isEmpty) {
        setState(() {
          _error =
              'No tests enabled for this physician '
              '(configured: ${configuredTestIds.join(', ')}). '
              'Enable tests in the physician dashboard, then try again.';
        });
        return;
      }

      setState(() => _step = _Step.running);

      final participants = ParticipantRepository();
      final sessions = SessionRepository();
      final runner = SequentialTestRunner();

      await participants.ensureParticipant(
        participantId: participantId,
        clientId: _physician.clientId,
      );

      final sessionId = await sessions.startSession(
        participantId: participantId,
        physicianId: _physician.id,
        clientId: _physician.clientId,
        testIds: runnableTestIds,
        locale: _locale.languageCode,
      );

      if (!mounted) return;

      await runner.runSession(
        context: context,
        locale: _locale,
        l10n: lookupKioskLocalizations(_locale),
        enabledTestIds: runnableTestIds,
        onTestCompleted: (result) => sessions.saveTestResult(
          sessionId: sessionId,
          testId: result.testId,
          participantId: participantId,
          physicianId: _physician.id,
          clientId: _physician.clientId,
          metrics: result.metrics,
        ),
      );

      await sessions.completeSession(sessionId);

      if (mounted) setState(() => _step = _Step.done);
    } catch (e) {
      if (mounted) {
        setState(() {
          _step = _Step.participantId;
          _error = e.toString();
        });
        _refreshSessionTests();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
