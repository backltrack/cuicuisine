import 'package:flutter_test/flutter_test.dart';
import 'package:cuicuisine/utilities/app_version.dart';

void main() {
  test('newer version or build, labels', () {
    const phone = AppVersion('1.1.0', 1);
    expect(const AppVersion('', 26062700).isNewerThan(phone), isTrue, reason: 'legacy APK name, build date');
    expect(const AppVersion('1.1.0', 26120221).isNewerThan(const AppVersion('1.1.0', 26120221)), isFalse);
    expect(const AppVersion('1.2.0', 26120101).isNewerThan(const AppVersion('1.1.0', 26120221)), isTrue);
    expect(const AppVersion('1.1.0', 26120301).isNewerThan(const AppVersion('1.2.0', 26120221)), isFalse);
    expect(const AppVersion('1.1.0', 26120221).label, '1.1.0 (26120221)');
    expect(phone.label, '1.1.0');
  });
}
