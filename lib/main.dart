import 'package:flutter/material.dart';
import 'package:goal_master/core/data/services/notification_service.dart';
import 'package:goal_master/core/domain/domain.dart';
import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';
import 'package:goal_master/features/add_event/domain/entities/calendar_event_with_factory.dart';
import 'package:goal_master/features/add_plan/domain/domain.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/app.dart';
import 'package:goal_master/app/di/di.dart' as di;
import 'package:ai_features/ai_llm/domain/datasources/llm_datasource.dart';
// import 'package:ai_features/ai_llm/di/llm_di.dart' as llm_di;
//to build project without cactus - comment some code here, in app.dart, in pubspec.yaml, then flutter pub get

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(DatableEventAdapter());
  Hive.registerAdapter(CalendarEventAdapter());
  Hive.registerAdapter(CalendarEventWithFactoryAdapter());
  Hive.registerAdapter(PlanAdapter());
  Hive.registerAdapter(TodoTaskAdapter());

   await di.setupDependencies();
   await di.getIt<NotificationService>().initialize();
   await di.getIt.allReady();

  // try {
  //   await di.getIt<LlmDatasource>().init();
  // } catch (e) {
  //   print('LLM init failed: $e');
  // }


  // llm_di.setupDependencies();




  runApp(const MyApp());
}