import 'package:flutter_test/flutter_test.dart';
import 'package:mygymapp/core/utils/format_utils.dart';
import 'package:mygymapp/core/utils/unit_converter.dart';
import 'package:mygymapp/features/profile/domain/entities/user_profile.dart';

void main() {
  test('feet and inches are formatted from total inches', () {
    expect(formatFeetInches(67), '5\' 7"');
    expect(formatFeetInches(72), '6\' 0"');
    expect(formatFeetInches(39), '3\' 3"');
  });

  test('height is shown in the user unit', () {
    expect(formatHeight(170, HeightUnit.cm), '170 cm');
    expect(formatHeight(170.18, HeightUnit.ftIn), '5\' 7"');
    expect(formatHeight(177.8, HeightUnit.ftIn), '5\' 10"');
  });

  test('unit labels', () {
    expect(UnitConverter.heightLabel(HeightUnit.cm), 'cm');
    expect(UnitConverter.heightLabel(HeightUnit.ftIn), 'ft / in');
  });

  test('ft/in is stored with the legacy "inch" JSON value', () {
    const profile = UserProfile(heightUnit: HeightUnit.ftIn);
    expect(profile.toJson()['heightUnit'], 'inch');
    expect(UserProfile.fromJson({'heightUnit': 'inch'}).heightUnit, HeightUnit.ftIn);
  });
}
