import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/config/ai_config.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/fade_in.dart';
import '../../../core/widgets/state_views.dart';
import '../../../data/models/coach_message.dart';
import '../../../data/models/exercise.dart';
import '../../goals/providers/goals_provider.dart';
import '../../workouts/providers/exercise_provider.dart';
import '../../workouts/providers/workout_provider.dart';
import '../../workouts/widgets/exercise_tile.dart';
import '../../workouts/widgets/exercises_builder.dart';
import '../coach_prompt.dart';
import '../providers/coach_provider.dart';

class CoachScreen extends StatelessWidget {
  const CoachScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final coach = context.watch<CoachProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.coachTitle),
        actions: [
          if (coach.messages.isNotEmpty)
            IconButton(
              tooltip: l10n.coachNew,
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: coach.clear,
            ),
        ],
      ),
      body: SafeArea(
        child: switch (coach) {
          CoachProvider(isSupported: false) => EmptyState(
            icon: Icons.auto_awesome_rounded,
            title: l10n.coachTitle,
            message: l10n.coachErrorNotConfigured,
          ),
          CoachProvider(hasConsent: false) => _Consent(
            onAccept: coach.giveConsent,
          ),
          // Le coach ne propose que des exercices du catalogue.
          _ => ExercisesBuilder(builder: (_, _) => const _Conversation()),
        },
      ),
    );
  }
}

/// Première ouverture : ce que fait le coach et ce qui part chez Google.
class _Consent extends StatelessWidget {
  const _Consent({required this.onAccept});

  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      children: [
        Icon(
          Icons.auto_awesome_rounded,
          size: 56,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.coachWelcome,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        line(Icons.cloud_upload_outlined, l10n.coachPrivacySent),
        line(Icons.lock_outline_rounded, l10n.coachPrivacyKept),
        line(Icons.edit_off_outlined, l10n.coachPrivacyAdvice),
        line(Icons.health_and_safety_outlined, l10n.coachNotDoctor),
        const SizedBox(height: 8),
        PrimaryButton(label: l10n.coachAccept, onPressed: onAccept),
      ],
    );
  }
}

class _Conversation extends StatefulWidget {
  const _Conversation();

  @override
  State<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<_Conversation> {
  final _input = TextEditingController();
  final _lastReply = GlobalKey();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  ({String instructions, List<String> exerciseIds}) _context() {
    final exercises = context.read<ExerciseProvider>().exercises;
    final now = clock.now();
    return (
      instructions: coachInstructions(
        language: Localizations.localeOf(context).languageCode,
        exercises: exercises,
        recentWorkouts: context.read<WorkoutProvider>().since(
          DateTime(now.year, now.month, now.day - 14),
        ),
        activeGoals: context.read<GoalsProvider>().active,
      ),
      exerciseIds: [for (final exercise in exercises) exercise.id],
    );
  }

  /// Montre le début de la réponse, même suivie de plusieurs exercices.
  void _showReply() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final reply = _lastReply.currentContext;
      if (!mounted || reply == null) return;
      // Liste inversée : 1 correspond au haut de l'écran.
      Scrollable.ensureVisible(
        reply,
        alignment: 1,
        duration: const Duration(milliseconds: 250),
      );
    });
  }

  Future<void> _send(String text) async {
    final coach = context.read<CoachProvider>();
    if (coach.isReplying || text.trim().isEmpty) return;
    _input.clear();
    final data = _context();
    await coach.send(
      text,
      instructions: data.instructions,
      exerciseIds: data.exerciseIds,
    );
    _showReply();
  }

  Future<void> _retry() async {
    final data = _context();
    await context.read<CoachProvider>().retry(
      instructions: data.instructions,
      exerciseIds: data.exerciseIds,
    );
    _showReply();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final coach = context.watch<CoachProvider>();
    final messages = coach.messages;
    // Du plus récent au plus ancien : la liste reste calée en bas.
    final items = [
      if (coach.isReplying) const _Typing(),
      if (coach.failure case final failure?)
        _Failure(message: l10n.coachFailure(failure), onRetry: _retry),
      for (final message in messages.reversed)
        _Message(
          key: message == messages.last && !message.isUser ? _lastReply : null,
          message: message,
        ),
    ];
    return Column(
      children: [
        Expanded(
          child: items.isEmpty
              ? _Suggestions(onChoose: _send)
              : ListView.separated(
                  reverse: true,
                  padding: const EdgeInsets.all(AppTheme.pagePadding),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => items[index],
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pagePadding,
            8,
            AppTheme.pagePadding,
            8,
          ),
          child: Column(
            children: [
              TextField(
                controller: _input,
                minLines: 1,
                maxLines: 4,
                maxLength: AiConfig.maxQuestionLength,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                decoration: InputDecoration(
                  hintText: l10n.coachHint,
                  counterText: '',
                  suffixIcon: IconButton(
                    tooltip: l10n.coachSend,
                    icon: const Icon(Icons.send_rounded),
                    onPressed: coach.isReplying
                        ? null
                        : () => _send(_input.text),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.coachDisclaimer,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onChoose});

  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      children: [
        const SizedBox(height: 16),
        Text(
          l10n.coachEmptyTitle,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        for (final (icon, text) in [
          (Icons.timer_outlined, l10n.coachAskShort),
          (Icons.insights_rounded, l10n.coachAskWeek),
          (Icons.accessibility_new_rounded, l10n.coachAskSquat),
          (Icons.restaurant_rounded, l10n.coachAskFood),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: Icon(icon, color: theme.colorScheme.primary),
                title: Text(text),
                onTap: () => onChoose(text),
              ),
            ),
          ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.message});

  final CoachMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final exercises = _exercises(context);
    return FadeIn(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: message.isUser
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.82,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: message.isUser
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: SelectableText(
                    message.text,
                    style: TextStyle(
                      color: message.isUser
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
          for (final exercise in exercises)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ExerciseTile(exercise: exercise, animated: false),
            ),
          if (exercises.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: PrimaryButton(
                label: context.l10n.workoutStartAll(exercises.length),
                icon: Icons.play_arrow_rounded,
                onPressed: () => Navigator.of(context).pushNamed(
                  AppRoutes.activeWorkout,
                  arguments: ActiveWorkoutArgs(
                    exerciseIds: [for (final e in exercises) e.id],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Exercise> _exercises(BuildContext context) {
    if (message.exerciseIds.isEmpty) return const [];
    final all = context.watch<ExerciseProvider>().exercises;
    return [
      for (final id in message.exerciseIds)
        ...all.where((exercise) => exercise.id == id),
    ];
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
      const SizedBox(width: 12),
      Flexible(child: Text(context.l10n.coachThinking)),
    ],
  );
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        Icons.error_outline_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(message)),
      TextButton(onPressed: onRetry, child: Text(context.l10n.actionRetry)),
    ],
  );
}
