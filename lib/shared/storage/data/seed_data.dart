import '../../../core/utils/id_generator.dart';
import '../../../features/profile/domain/entities/user_profile.dart';
import '../../../features/records/domain/entities/personal_record.dart';
import '../../../features/records/domain/entities/weight_entry.dart';
import '../../../features/schedule/domain/entities/exercise_item.dart';
import '../../../features/schedule/domain/entities/workout_schedule.dart';
import '../domain/app_data.dart';

/// Example dataset used on first launch (or after a reset).
abstract final class SeedData {
  static AppData build({DateTime? now}) {
    final base = now ?? DateTime.now();
    DateTime day(int offset) =>
        DateTime(base.year, base.month, base.day + offset);

    ExerciseItem ex(String name, int sets, int reps, double kg,
            {bool done = false}) =>
        ExerciseItem(
          id: generateId(),
          name: name,
          sets: sets,
          reps: reps,
          weightKg: kg,
          completed: done,
        );

    PersonalRecord pr(String name, double kg, int reps, int daysAgo) =>
        PersonalRecord(
          id: generateId(),
          exerciseName: name,
          weightKg: kg,
          reps: reps,
          date: day(-daysAgo),
        );

    return AppData(
      profile: const UserProfile(),
      weightEntries: [
        for (final (daysAgo, kg) in const [
          (75, 72.0),
          (58, 71.2),
          (41, 71.8),
          (24, 70.6),
          (6, 70.0),
        ])
          WeightEntry(id: generateId(), weightKg: kg, date: day(-daysAgo)),
      ],
      schedules: [
        WorkoutSchedule(
          id: generateId(),
          title: 'Full Body',
          scheduledDate: day(-3),
          completed: true,
          exercises: [
            ex('Squat', 4, 8, 80, done: true),
            ex('Romanian Deadlift', 3, 10, 70, done: true),
            ex('Pull-ups', 3, 8, 0, done: true),
          ],
        ),
        WorkoutSchedule(
          id: generateId(),
          title: 'Push Day',
          scheduledDate: day(0),
          exercises: [
            ex('Dips', 4, 10, 0),
            ex('Bench Press', 4, 8, 60),
            ex('Overhead Press', 3, 10, 35),
            ex('Lateral Raises', 3, 15, 8),
            ex('Triceps Pushdown', 3, 12, 25),
          ],
        ),
        WorkoutSchedule(
          id: generateId(),
          title: 'Pull Day',
          scheduledDate: day(2),
          exercises: [
            ex('Deadlift', 4, 5, 100),
            ex('Barbell Row', 4, 8, 60),
            ex('Lat Pulldown', 3, 10, 55),
            ex('Biceps Curl', 3, 12, 14),
          ],
        ),
        WorkoutSchedule(
          id: generateId(),
          title: 'Leg Day',
          scheduledDate: day(4),
          exercises: [
            ex('Squat', 4, 8, 80),
            ex('Leg Press', 3, 12, 140),
            ex('Leg Curl', 3, 12, 40),
            ex('Calf Raises', 4, 15, 50),
          ],
        ),
      ],
      records: [
        // Progression on Dips (additional kg), handy for the first chart.
        pr('Dips', 0, 12, 56),
        pr('Dips', 5, 10, 42),
        pr('Dips', 7.5, 10, 28),
        pr('Dips', 10, 8, 14),
        pr('Dips', 12.5, 8, 3),
        pr('Bench Press', 70, 5, 20),
        pr('Squat', 100, 5, 18),
        pr('Deadlift', 130, 3, 10),
      ],
    );
  }
}
