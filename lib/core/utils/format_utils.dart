import '../../features/profile/domain/entities/user_profile.dart';
import 'unit_converter.dart';

/// 60.0 -> "60", 62.5 -> "62.5"
String formatNumber(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

/// Load stored in kg, shown in the user's unit ("60 kg", "132.3 lbs").
String formatLoad(double kg, WeightUnit unit) {
  if (kg <= 0) return 'Bodyweight';
  final display = UnitConverter.weightToDisplay(kg, unit);
  return '${formatNumber(display)} ${UnitConverter.weightLabel(unit)}';
}

/// 67 total inches -> 5' 7"
String formatFeetInches(int totalInches) =>
    '${totalInches ~/ 12}\' ${totalInches % 12}"';

/// Height stored in cm, shown in the user's unit: "170 cm" or 5' 7".
String formatHeight(double cm, HeightUnit unit) {
  if (unit == HeightUnit.cm) return '${cm.round()} cm';
  return formatFeetInches(UnitConverter.cmToInch(cm).round());
}
