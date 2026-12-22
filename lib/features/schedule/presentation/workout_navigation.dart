import 'package:flutter/material.dart';

import '../../../core/navigation/app_routes.dart';
import 'screens/workout_session_screen.dart';

/// Hero tag shared by a workout card and its full-screen session.
String workoutHeroTag(String scheduleId) => 'workout_$scheduleId';

void openWorkout(BuildContext context, String scheduleId) {
  Navigator.of(context).push(
    containerRoute(WorkoutSessionScreen(scheduleId: scheduleId)),
  );
}
