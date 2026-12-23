import 'package:fake_async/fake_async.dart';
import 'package:fitlife/core/utils/duration_format.dart';
import 'package:fitlife/data/models/exercise.dart';
import 'package:fitlife/features/workouts/calorie_estimate.dart';
import 'package:fitlife/features/workouts/providers/workout_session.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _exercise(String id, {int sets = 2, int? reps, int? hold}) => Exercise(
  id: id,
  nameKey: id,
  descriptionKey: id,
  category: ExerciseCategory.strength,
  muscleGroups: const [MuscleGroup.core],
  difficulty: Difficulty.beginner,
  durationMinutes: 5,
  defaultSets: sets,
  defaultReps: reps,
  holdSeconds: hold,
);

void main() {
  void run(
    List<Exercise> exercises,
    void Function(FakeAsync time, WorkoutSession session) body,
  ) => fakeAsync((time) {
    final session = WorkoutSession(exercises);
    body(time, session);
    session.dispose();
  }, initialTime: DateTime(2026, 12, 23, 10));

  test('répétitions : préparation, série validée à la main, repos, fin', () {
    run([_exercise('a', reps: 15)], (time, session) {
      expect(session.phase, SessionPhase.ready);
      time.elapse(const Duration(seconds: 5));
      expect(session.phase, SessionPhase.work);
      expect(session.elapsed, Duration.zero);

      time.elapse(const Duration(seconds: 40));
      expect(session.phase, SessionPhase.work);
      session.next();
      expect(session.phase, SessionPhase.rest);
      expect(session.currentSet, 2);
      expect(session.progress, 0.5);

      time.elapse(const Duration(seconds: 30));
      expect(session.phase, SessionPhase.work);
      time.elapse(const Duration(seconds: 20));
      session.next();
      expect(session.phase, SessionPhase.finished);
      expect(session.elapsed, const Duration(seconds: 90));
    });
  });

  test('posture : la série se termine seule', () {
    run([_exercise('a', sets: 1, hold: 30)], (time, session) {
      time.elapse(const Duration(seconds: 5 + 29));
      expect(session.phase, SessionPhase.work);
      expect(secondsLeft(session.remaining!), 1);
      time.elapse(const Duration(seconds: 1));
      expect(session.phase, SessionPhase.finished);
    });
  });

  test('la pause arrête le chronomètre et le compte à rebours', () {
    run([_exercise('a', hold: 30)], (time, session) {
      time.elapse(const Duration(seconds: 15));
      session.togglePause();
      time.elapse(const Duration(minutes: 10));
      session.next(); // Sans effet pendant la pause.
      expect(session.elapsed, const Duration(seconds: 10));
      expect(session.remaining, const Duration(seconds: 20));
      session.togglePause();
      time.elapse(const Duration(seconds: 5));
      expect(session.elapsed, const Duration(seconds: 15));
    });
  });

  test('après une longue absence, une seule étape est franchie', () {
    run([_exercise('a', sets: 5, hold: 30)], (time, session) {
      time.elapse(const Duration(seconds: 6));
      time.elapseBlocking(const Duration(minutes: 20));
      time.elapse(const Duration(milliseconds: 200));
      expect(session.completedSets, 1);
      expect(session.phase, SessionPhase.rest);
    });
  });

  test('exercice passé puis arrêt : seules les séries faites comptent', () {
    run([_exercise('a', reps: 10), _exercise('b', reps: 10)], (time, session) {
      session.next();
      session.skipExercise();
      expect(session.exercise.id, 'b');
      session.next();
      time.elapse(const Duration(seconds: 60));
      session.next();
      session.finish();
      final workout = session.toWorkout(id: 'w', userId: 'u', title: 't')!;
      expect(workout.exerciseResults.map((r) => r.completedSets), [0, 1]);
      expect(workout.durationSeconds, 60);
      expect(workout.estimatedCalories, 5);
      expect(workout.completedAt!.isAfter(workout.startedAt), isTrue);
    });
  });

  test('aucune série faite : rien à enregistrer', () {
    run([_exercise('a', reps: 10)], (time, session) {
      session.finish();
      expect(session.toWorkout(id: 'w', userId: 'u', title: 't'), isNull);
    });
  });

  test('calories selon la durée, la catégorie et le poids', () {
    const tenMinutes = Duration(minutes: 10);
    expect(estimateCalories([(ExerciseCategory.cardio, tenMinutes)]), 98);
    expect(
      estimateCalories([(ExerciseCategory.cardio, tenMinutes)], weightKg: 50),
      70,
    );
  });

  test('format des durées', () {
    expect(formatDuration(const Duration(seconds: 249)), '04:09');
    expect(formatDuration(const Duration(minutes: 64, seconds: 9)), '1:04:09');
  });
}
