import 'package:sqflite/sqflite.dart';
import 'package:bloody/features/donations/domain/donation.dart';

class DonationRepository {
  DonationRepository(this._database);

  final Future<Database> _database;

  Future<List<Donation>> getDonations() async {
    final db = await _database;
    final result = await db.query('donations', orderBy: 'date DESC');
    return result.map((e) => Donation.fromMap(e)).toList();
  }

  Future<int> addDonation(Donation donation) async {
    final db = await _database;
    return db.insert('donations', donation.toMap());
  }

  Future<void> updateDonation(Donation donation) async {
    final db = await _database;
    await db.update(
      'donations',
      donation.toMap(),
      where: 'id = ?',
      whereArgs: [donation.id],
    );
  }

  Future<void> deleteDonation(int id) async {
    final db = await _database;
    await db.delete('donations', where: 'id = ?', whereArgs: [id]);
  }
}
