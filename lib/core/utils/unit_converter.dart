import '../../features/profile/domain/entities/user_profile.dart';

abstract final class UnitConverter {
  static const double _kgToLbs = 2.2046226218;
  static const double _cmPerInch = 2.54;

  static double kgToLbs(double kg) => kg * _kgToLbs;
  static double lbsToKg(double lbs) => lbs / _kgToLbs;
  static double cmToInch(double cm) => cm / _cmPerInch;
  static double inchToCm(double inch) => inch * _cmPerInch;

  /// Canonical kg -> value in the user's unit.
  static double weightToDisplay(double kg, WeightUnit unit) =>
      unit == WeightUnit.kg ? kg : kgToLbs(kg);

  /// Value typed by the user (in [unit]) -> canonical kg.
  static double weightFromDisplay(double value, WeightUnit unit) =>
      unit == WeightUnit.kg ? value : lbsToKg(value);

  static double heightToDisplay(double cm, HeightUnit unit) =>
      unit == HeightUnit.cm ? cm : cmToInch(cm);

  static double heightFromDisplay(double value, HeightUnit unit) =>
      unit == HeightUnit.cm ? value : inchToCm(value);

  static String weightLabel(WeightUnit unit) =>
      unit == WeightUnit.kg ? 'kg' : 'lbs';

  static String heightLabel(HeightUnit unit) =>
      unit == HeightUnit.cm ? 'cm' : 'ft / in';
}
