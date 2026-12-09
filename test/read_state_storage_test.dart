import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice_101/features/notices/data/read_state_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('read-state overrides survive storage recreation', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final firstPreferences = await SharedPreferences.getInstance();
    final firstStorage = ReadStateStorage(firstPreferences);
    expect(await firstStorage.saveOverrides(<String, bool>{'n_001': true, 'n_002': false}), isTrue);

    final secondPreferences = await SharedPreferences.getInstance();
    final secondStorage = ReadStateStorage(secondPreferences);
    expect(secondStorage.readOverrides(), <String, bool>{'n_001': true, 'n_002': false});
  });

  test('concurrent writes preserve every notice override', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final storage = ReadStateStorage(preferences);

    await Future.wait(<Future<bool>>[
      storage.saveOverrides(<String, bool>{'n_001': true}),
      storage.saveOverrides(<String, bool>{'n_002': true}),
      storage.saveOverrides(<String, bool>{'n_003': false}),
    ]);

    expect(
      storage.readOverrides(),
      <String, bool>{'n_001': true, 'n_002': true, 'n_003': false},
    );
  });
}
