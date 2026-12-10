import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app.dart';
import '../data/nato_alphabet.dart';
import '../models/round_result.dart';
import '../providers/audio_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/rounds.dart';
import '../providers/voice_quiz_provider.dart';
import '../providers/voice_quiz_settings_provider.dart';
import '../theme/notes_theme.dart';
import '../widgets/ui.dart';

// ---------------------------------------------------------------------------
// Entry point — gates on whether voice quiz is enabled. The quiz content is a
// separate widget so voiceQuizProvider (and the microphone) is only started
// after the user has opted in.
// ---------------------------------------------------------------------------

class VoiceQuizScreen extends ConsumerWidget {
  const VoiceQuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(voiceQuizEnabledProvider);
    return Scaffold(
      body: SafeArea(
        child: enabled
            ? const _VoiceQuizContent()
            : Column(
                children: [
                  ScreenTopBar(
                    onClose: () => leaveScreen(context),
                    middle: Text('Say it!', style: context.palette.display(20)),
                  ),
                  Expanded(
                    child: _EnablePromptView(
                      onEnable: () => ref
                          .read(voiceQuizEnabledProvider.notifier)
                          .setEnabled(true),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _EnablePromptView extends StatelessWidget {
  final VoidCallback onEnable;

  const _EnablePromptView({required this.onEnable});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: PageWidth(
          maxWidth: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                      color: p.tint(p.primary), shape: BoxShape.circle),
                  child: Icon(Icons.mic_none, size: 52, color: p.primary),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                header: true,
                child: Text('Say it!',
                    textAlign: TextAlign.center, style: p.display(30)),
              ),
              const SizedBox(height: 12),
              Text(
                'You see a letter, you say its code word, and the app checks what it heard. '
                'This uses your microphone. Nothing is recorded or kept.',
                textAlign: TextAlign.center,
                style: p.body(16, color: p.muted),
              ),
              const SizedBox(height: 28),
              BigButton(label: 'Turn on voice quiz', onPressed: onEnable),
              const SizedBox(height: 12),
              Text(
                'You can turn it off in Settings at any time.',
                textAlign: TextAlign.center,
                style: p.body(13, color: p.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceQuizContent extends ConsumerStatefulWidget {
  const _VoiceQuizContent();

  @override
  ConsumerState<_VoiceQuizContent> createState() => _VoiceQuizContentState();
}

class _VoiceQuizContentState extends ConsumerState<_VoiceQuizContent> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back from the phone's Settings, the microphone may now be allowed.
    _lifecycle = AppLifecycleListener(
        onResume: () =>
            ref.read(voiceQuizProvider.notifier).recheckPermission());
    // Reopening the quiz asks again too.
    Future.microtask(() {
      if (mounted) ref.read(voiceQuizProvider.notifier).recheckPermission();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = ref.watch(voiceQuizProvider);
    final notifier = ref.read(voiceQuizProvider.notifier);

    void close() {
      notifier.cancelListening();
      leaveScreen(context);
    }

    void next() {
      notifier.next();
      final s = ref.read(voiceQuizProvider);
      if (!s.isComplete) return;
      final previousBest = s.results.isEmpty
          ? 0
          : ref
              .read(progressProvider.notifier)
              .recordScore('voice', s.rightCount);
      context.pushReplacement(
        '/results',
        extra: RoundResult(
          kind: 'voice',
          right: s.rightCount,
          answered: s.results.length,
          misses: s.misses,
          newlyKnown: s.newlyKnown,
          previousBest: previousBest,
        ),
      );
    }

    final showProgress = !state.isComplete &&
        state.status != VoiceQuizStatus.permissionDenied &&
        state.status != VoiceQuizStatus.offlineUnavailable;
    return PopScope(
      // The system back button also stops the microphone.
      onPopInvokedWithResult: (_, __) => notifier.cancelListening(),
      child: Column(
        children: [
          ScreenTopBar(
            onClose: close,
            closeLabel: 'Quit to home',
            middle: showProgress
                ? CountProgress(current: state.progress, total: state.total)
                : Text('Say it!', style: p.display(20)),
          ),
          Expanded(
            child: switch (state) {
              _ when state.status == VoiceQuizStatus.permissionDenied =>
                _PermissionDeniedView(onRetry: notifier.retryPermission),
              _ when state.status == VoiceQuizStatus.offlineUnavailable =>
                _OfflineUnavailableView(
                    onUseOnline: notifier.useOnlineRecognition),
              _ when state.isComplete =>
                _CompletionView(onRestart: notifier.restart),
              _ => _QuizView(state: state, onNext: next),
            },
          ),
        ],
      ),
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  final VoidCallback onRetry;

  const _PermissionDeniedView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: PageWidth(
          maxWidth: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.mic_off_outlined, size: 64, color: p.wrong),
              const SizedBox(height: 20),
              Text('The microphone is off',
                  style: p.display(24), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(
                'To use the voice quiz, allow microphone and speech recognition access for '
                '$appName in your phone’s Settings, then come back. Or practice with the '
                'flashcards instead.',
                style: p.body(15),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              BigButton(label: 'Try again', onPressed: onRetry),
              const SizedBox(height: 10),
              const _FlashcardsButton(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown on phones that can't recognize speech offline. The online speech
/// service is the learner's choice, as the spoken word leaves the phone.
class _OfflineUnavailableView extends StatelessWidget {
  final VoidCallback onUseOnline;

  const _OfflineUnavailableView({required this.onUseOnline});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final service = Theme.of(context).platform == TargetPlatform.iOS
        ? 'Apple’s'
        : 'your phone’s';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: PageWidth(
          maxWidth: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.cloud_off_outlined, size: 64, color: p.muted),
              const SizedBox(height: 20),
              Text('Offline listening isn’t available',
                  style: p.display(24), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(
                'This phone can’t recognize speech without the internet. The voice quiz '
                'can use $service online speech service instead: each word you say is '
                'sent to it to be recognized. $appName itself keeps nothing.',
                style: p.body(15),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('You can turn this off again in Settings.',
                  style: p.body(13, color: p.muted),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              BigButton(
                  label: 'Use online recognition', onPressed: onUseOnline),
              const SizedBox(height: 10),
              const _FlashcardsButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionView extends StatelessWidget {
  final VoidCallback onRestart;

  const _CompletionView({required this.onRestart});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: PageWidth(
          maxWidth: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.check_circle_outline, size: 72, color: p.primary),
              const SizedBox(height: 16),
              Text('Done!', textAlign: TextAlign.center, style: p.display(44)),
              const SizedBox(height: 8),
              Text("You've said all 26 code words.",
                  textAlign: TextAlign.center,
                  style: p.body(16, color: p.muted)),
              const SizedBox(height: 32),
              BigButton(label: 'Go again', onPressed: onRestart),
              const SizedBox(height: 10),
              BigButton(
                  label: 'Home',
                  outlined: true,
                  onPressed: () => leaveScreen(context)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizView extends ConsumerWidget {
  final VoiceQuizState state;
  final VoidCallback onNext;

  const _QuizView({required this.state, required this.onNext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final notifier = ref.read(voiceQuizProvider.notifier);
    final letter = state.currentLetter!;
    final word = state.currentNatoWord ?? '';
    final status = state.status;
    final answered = status == VoiceQuizStatus.correct ||
        status == VoiceQuizStatus.incorrect;
    final entry = NatoData.entries.firstWhere((e) => e.letter == letter);

    final hero = PopShake(
      trigger: answered ? '$letter$status' : null,
      shake: status == VoiceQuizStatus.incorrect,
      child: Telegram(
        child: Stack(
          children: [
            Align(
                alignment: Alignment.topLeft,
                child: RubberStamp('CARD ${state.progress}')),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 30),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        label: 'Letter $letter',
                        excludeSemantics: true,
                        child: Text(letter,
                            style: p
                                .display(150, color: p.primary)
                                .copyWith(height: 1)),
                      ),
                      const SizedBox(height: 6),
                      if (answered) ...[
                        Text(word, style: p.display(40)),
                        Text(entry.pronunciation,
                            style: p.tape(18, color: p.muted)),
                        TextButton.icon(
                          onPressed: () =>
                              ref.read(audioProvider.notifier).toggle(word),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('Hear it'),
                        ),
                      ] else
                        Text('Say the code word for $letter',
                            style: p.body(16, color: p.muted)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final Widget middle = switch (status) {
      VoiceQuizStatus.correct => FeedbackBanner(
          key: const ValueKey('right'),
          right: true,
          title: 'Copy that!',
          message: 'We heard “${state.heardWord ?? word}”.',
        ),
      VoiceQuizStatus.incorrect => FeedbackBanner(
          key: const ValueKey('wrong'),
          right: false,
          title: 'Say again',
          message:
              'We heard “${state.heardWord ?? '?'}”. The code word for $letter is $word.',
        ),
      VoiceQuizStatus.noSpeech => FeedbackBanner(
          key: const ValueKey('none'),
          right: false,
          icon: Icons.hearing_disabled_outlined,
          colorOverride: p.muted,
          title: "Didn't catch that",
          message: 'Try again, a little closer to the phone.',
        ),
      VoiceQuizStatus.listening => Semantics(
          key: const ValueKey('listening'),
          liveRegion: true,
          child: Text(
            'Listening…',
            textAlign: TextAlign.center,
            style: p.body(18, color: p.primary, weight: FontWeight.w700),
          ),
        ),
      VoiceQuizStatus.processing => Semantics(
          key: const ValueKey('processing'),
          liveRegion: true,
          child: Text(
            'Checking…',
            textAlign: TextAlign.center,
            style: p.body(18, color: p.primary, weight: FontWeight.w700),
          ),
        ),
      _ => const SizedBox.shrink(key: ValueKey('idle')),
    };

    final Widget buttons;
    if (answered) {
      final nextButton = BigButton(
        label: 'Next',
        icon: Icons.arrow_forward,
        iconAfter: true,
        semanticLabel: 'Next letter',
        onPressed: onNext,
      );
      buttons = status == VoiceQuizStatus.correct
          ? nextButton
          : Row(
              children: [
                // "Say again": another go. Only the first answer is scored.
                Expanded(
                  child: BigButton(
                    label: 'Try again',
                    outlined: true,
                    icon: Icons.mic,
                    semanticLabel: 'Say it again',
                    onPressed: notifier.startListening,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: nextButton),
              ],
            );
    } else if (status == VoiceQuizStatus.initializing ||
        status == VoiceQuizStatus.processing) {
      buttons = const Center(
        child: SizedBox(
            width: 56,
            height: 56,
            child: Padding(
                padding: EdgeInsets.all(14),
                child: CircularProgressIndicator(strokeWidth: 3))),
      );
    } else {
      buttons = _MicButton(
        listening: status == VoiceQuizStatus.listening,
        retry: status == VoiceQuizStatus.noSpeech,
        onTap: status == VoiceQuizStatus.listening
            ? notifier.cancelListening
            : notifier.startListening,
      );
    }

    return Stack(
      children: [
        QuizLayout(
          hero: hero,
          middle: middle,
          buttons: buttons,
          footer: TextButton.icon(
            onPressed: notifier.restart,
            icon: const Icon(Icons.restart_alt, size: 20),
            label: const Text('Restart round'),
          ),
        ),
        if (status == VoiceQuizStatus.correct)
          Positioned.fill(child: Celebration(key: ValueKey('c$letter'))),
      ],
    );
  }
}

/// The big round microphone button. While listening it pulses, and a second
/// tap stops listening.
class _MicButton extends StatefulWidget {
  final bool listening;
  final bool retry;
  final VoidCallback onTap;

  const _MicButton(
      {required this.listening, required this.retry, required this.onTap});

  @override
  State<_MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<_MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_MicButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.listening && !MediaQuery.of(context).disableAnimations) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final label = widget.listening
        ? 'Stop listening'
        : (widget.retry ? 'Try again' : 'Tap to speak');
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) => _pulse.value == 0
                        ? const SizedBox.shrink()
                        : Transform.scale(
                            scale: 1 + _pulse.value * 0.45,
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: p.primary
                                        .withValues(alpha: 1 - _pulse.value),
                                    width: 4),
                              ),
                            ),
                          ),
                  ),
                  Material(
                    color: widget.listening ? p.accent : p.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: widget.onTap,
                      child: SizedBox(
                        width: 88,
                        height: 88,
                        child: Icon(
                          widget.listening ? Icons.stop_rounded : Icons.mic,
                          size: 40,
                          color: widget.listening ? p.onAccent : p.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: p.body(15, weight: FontWeight.w700, color: p.primary)),
          ],
        ),
      ),
    );
  }
}

/// Leaves the voice quiz for the flashcards.
class _FlashcardsButton extends ConsumerWidget {
  const _FlashcardsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BigButton(
      label: 'Try the flashcards',
      outlined: true,
      onPressed: () {
        freshRoundIfDone(ref, '/letter-quiz');
        context.pushReplacement('/letter-quiz');
      },
    );
  }
}
