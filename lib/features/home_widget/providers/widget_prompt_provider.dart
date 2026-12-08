import 'package:bloody/features/home_widget/data/widget_prompt_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

final widgetPromptProvider = Provider(
  (ref) => WidgetPromptService(ref.read(sharedPrefsProvider)),
);
