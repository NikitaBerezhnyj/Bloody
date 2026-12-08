import 'package:bloody/features/backup/data/backup_service.dart';
import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/profile/data/user_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_db.dart';
import 'helpers/fixtures.dart';

void main() {
  useFakeDatabase();

  Future<void> fill() async {
    await UserService.saveUser(donor());
    await DonationService.addDonation(donation(DateTime(2026, 3, 2)));
  }

  Future<List<DateTime>> dates() async => [
    for (final d in await DonationService.getDonations()) d.date,
  ];

  test('a backup restores the profile and replaces the donations', () async {
    await fill();
    final backup = await BackupService.buildBackup();

    await DonationService.addDonation(donation(DateTime(2026, 9, 9)));

    expect(await BackupService.restoreBackup(backup), isTrue);
    expect(await dates(), [DateTime(2026, 3, 2)]);
    expect((await UserService.getUser())?.name, 'Olena');
  });

  test('reads a version 1 file written by an earlier release', () async {
    const file = '''
{"version":1,"exportedAt":"2026-05-01T10:00:00.000",
"users":[{"id":1,"name":"Taras","birthday":"1990-02-03T00:00:00.000","gender":"male","bloodType":"0-","createdAt":"2025-01-01T00:00:00.000"}],
"donations":[{"id":7,"date":"2026-04-20T00:00:00.000","time":"8:5","type":"donationPlasma","feeling":"feelingGood","notes":""}]}
''';

    expect(await BackupService.restoreBackup(file), isTrue);
    expect((await UserService.getUser())?.bloodType, '0-');
    final restored = (await DonationService.getDonations()).single;
    expect(restored.type, 'donationPlasma');
    expect((restored.time.hour, restored.time.minute), (8, 5));
  });

  test('a file that is not a backup changes nothing', () async {
    await fill();

    for (final content in [
      'not json',
      '[]',
      '{"users":[]}',
      '{"users":[],"donations":[{"nope":1}]}',
    ]) {
      expect(await BackupService.restoreBackup(content), isFalse);
    }
    expect(await dates(), [DateTime(2026, 3, 2)]);
    expect(await UserService.getUser(), isNotNull);
  });
}
