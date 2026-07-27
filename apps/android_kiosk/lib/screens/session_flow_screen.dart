import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_l10n/gen_l10n/kiosk_localizations.dart';
import 'package:kiosk_l10n/kiosk_l10n.dart';
import 'package:kiosk_test_runner/kiosk_test_runner.dart';
import 'package:kiosk_tests/kiosk_tests.dart';

import 'consent_flow_screens.dart';
import 'registration_screens.dart';

enum _Step {
  locale,
  participantId,
  consent,
  registration,
  passwordInfo,
  sessionNote,
  running,
  done,
}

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

  String? _phoneDigits;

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
      _phoneDigits = null;
    });
    _refreshSessionTests();
  }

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
              constraints: const BoxConstraints(maxWidth: 520),
              child: switch (_step) {
                _Step.locale => _buildLocaleStep(l10n),
                _Step.participantId => _buildParticipantStep(l10n),
                _Step.consent => ConsentFlowScreens(
                    l10n: l10n,
                    onExit: _enterParticipantStep,
                    onCompleted: _onConsentCompleted,
                  ),
                _Step.registration => RegistrationForm(
                    l10n: l10n,
                    phoneDigits: _phoneDigits!,
                    busy: _busy,
                    onSubmit: _onRegistrationSubmit,
                  ),
                _Step.passwordInfo => PasswordInfoScreen(
                    l10n: l10n,
                    phoneDigits: _phoneDigits!,
                    onContinue: () => setState(() => _step = _Step.sessionNote),
                  ),
                _Step.sessionNote => SessionNoteForm(
                    l10n: l10n,
                    busy: _busy,
                    onSubmit: _startSession,
                  ),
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
          l10n.enterPhoneNumber,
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
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: l10n.phoneNumberHint,
          ),
          enabled: !_busy,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _busy ? null : _lookupParticipant,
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

  Future<void> _lookupParticipant() async {
    final raw = _participantController.text.trim();
    final phone = ParticipantId.normalize(raw);
    if (!ParticipantId.isValid(phone)) {
      setState(() => _error = _l10n.invalidPhoneNumber);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final repo = ParticipantRepository();
      final participant = await repo.getByIdFromServer(phone);

      if (participant != null && participant.isBlockedByConsent) {
        setState(() => _error = _l10n.consentDeclinedMessage);
        return;
      }

      setState(() {
        _phoneDigits = phone;
      });

      if (participant == null || !participant.generalConsent.isRecorded) {
        setState(() => _step = _Step.consent);
        return;
      }

      if (!participant.isRegistered) {
        setState(() => _step = _Step.registration);
        return;
      }

      setState(() => _step = _Step.sessionNote);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onConsentCompleted(bool researchAccepted) async {
    final phone = _phoneDigits!;
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final repo = ParticipantRepository();
      await repo.recordConsent(
        participantId: phone,
        clientId: _physician.clientId,
        generalAccepted: true,
        researchAccepted: researchAccepted,
      );

      final updated = await repo.getByIdFromServer(phone);
      if (!mounted) return;

      setState(() {
        _step = updated?.isRegistered == true
            ? _Step.sessionNote
            : _Step.registration;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _step = _Step.participantId;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onRegistrationSubmit({
    required String name,
    required int age,
    required String gender,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final repo = ParticipantRepository();
      await repo.registerParticipant(
        participantId: _phoneDigits!,
        clientId: _physician.clientId,
        name: name,
        age: age,
        gender: gender,
      );

      if (!mounted) return;
      setState(() {
        _step = _Step.passwordInfo;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startSession(String note) async {
    final participantId = _phoneDigits!;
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

      // Prefer this patient's own assigned tests; fall back to the physician's
      // default template when they have none.
      final participant =
          await ParticipantRepository().getByIdFromServer(participantId);
      final configuredTestIds =
          (participant?.assignedTestIds.isNotEmpty ?? false)
              ? participant!.assignedTestIds
              : _physician.enabledTestIds;
      // The clinic kiosk runs questionnaires only — cognitive games live in the
      // MindCheck app. Strip any game id here so a legacy stored config can
      // never make a game appear for the patient at the kiosk.
      final questionnaireIds =
          configuredTestIds.where((id) => !TestIds.isGame(id)).toList();
      final runnableTestIds =
          TestRegistry.resolveRunnableIds(questionnaireIds);
      if (runnableTestIds.isEmpty) {
        setState(() {
          _error =
              'No tests configured for this patient '
              '(configured: ${configuredTestIds.join(', ')}). '
              'Assign tests in the physician dashboard, then try again.';
          _step = _Step.participantId;
        });
        return;
      }

      setState(() => _step = _Step.running);

      final sessions = SessionRepository();
      final runner = SequentialTestRunner();

      final sessionId = await sessions.startSession(
        participantId: participantId,
        physicianId: _physician.id,
        clientId: _physician.clientId,
        testIds: runnableTestIds,
        locale: _locale.languageCode,
        note: note,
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
          _step = _Step.sessionNote;
          _error = e.toString();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
