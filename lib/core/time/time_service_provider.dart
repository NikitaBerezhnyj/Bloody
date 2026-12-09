import 'package:bloody/core/time/time_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final timeServiceProvider = Provider((ref) => TimeService());

class CurrentDate extends Notifier<DateTime> {
  @override
  DateTime build() => ref.read(timeServiceProvider).getToday();

  void refresh() => state = ref.read(timeServiceProvider).getToday();
}

final currentDateProvider = NotifierProvider<CurrentDate, DateTime>(
  CurrentDate.new,
);
