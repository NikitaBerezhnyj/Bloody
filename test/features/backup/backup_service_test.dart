import 'package:bloody/core/db/app_database.dart';
import 'package:bloody/features/backup/data/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_db.dart';
import '../../helpers/fixtures.dart';

void main() {
  useFakeDatabase();

  BackupService backups() => BackupService(openAppDatabase());

  Future<void> fill() async {
    await userRepository().saveUser(donor());
    await donationRepository().addDonation(donation(DateTime(2026, 3, 2)));
  }

  Future<List<DateTime>> dates() async => [
    for (final d in await donationRepository().getDonations()) d.date,
  ];

  test('a backup restores the profile and replaces the donations', () async {
    await fill();
    final backup = bloodyBackup.encode(await backups().buildBackup());

    await donationRepository().addDonation(donation(DateTime(2026, 9, 9)));

    expect(await backups().restoreBackup(bloodyBackup.decode(backup)), isTrue);
    expect(await dates(), [DateTime(2026, 3, 2)]);
    expect((await userRepository().getUser())?.bloodType, 'A+');
  });

  test('data of another shape changes nothing', () async {
    await fill();

    for (final data in <Map<String, dynamic>>[
      {},
      {'users': []},
      {
        'users': [],
        'donations': [
          {'nope': 1},
        ],
      },
    ]) {
      expect(await backups().restoreBackup(data), isFalse, reason: '$data');
    }
    expect(await dates(), [DateTime(2026, 3, 2)]);
    expect(await userRepository().getUser(), isNotNull);
  });
}
