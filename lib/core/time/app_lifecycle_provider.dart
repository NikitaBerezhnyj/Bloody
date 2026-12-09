import 'package:bloody/core/time/app_lifecycle_handler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appLifecycleProvider = Provider((ref) {
  final handler = AppLifecycleHandler(ref);

  WidgetsBinding.instance.addObserver(handler);

  ref.onDispose(() {
    WidgetsBinding.instance.removeObserver(handler);
  });

  return handler;
});
