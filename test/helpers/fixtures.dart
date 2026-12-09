import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:flutter/material.dart';

Donation donation(
  DateTime date, {
  int? id,
  String type = 'donationWholeBlood',
  TimeOfDay time = const TimeOfDay(hour: 12, minute: 0),
}) => Donation(id: id, date: date, time: time, type: type);

User donor({String gender = 'male', DateTime? birthday}) => User(
  name: 'Olena',
  birthday: birthday ?? DateTime(1995, 4, 17),
  gender: gender,
  bloodType: 'A+',
);

DateTime today() => daysAgo(0);

DateTime daysAgo(int n) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - n);
}
