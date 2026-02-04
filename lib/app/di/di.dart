import 'package:get_it/get_it.dart';
import 'package:goal_master/core/data/repositories/todo_task_repository_hive_impl.dart';
import 'package:goal_master/core/data/services/basic_schedule_algorithm_impl.dart';
import 'package:goal_master/core/data/services/notification_service.dart';
import 'package:goal_master/core/data/services/unified_events_aggregator.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';
import 'package:goal_master/core/domain/services/schedule_algorithm.dart';
import 'package:goal_master/features/add_event/data/repositories/calendar_event_repository_hive_impl.dart';
import 'package:goal_master/features/add_event/domain/entities/entities.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';
import 'package:goal_master/features/add_plan/data/datasources/plan_local_datasource_mock_impl.dart';
import 'package:goal_master/features/add_plan/data/repositories/plan_repository_hive_impl.dart';
import 'package:goal_master/features/add_plan/data/services/plan_generator_cactus_impl.dart';
import 'package:goal_master/features/add_plan/data/services/plan_generator_mock_impl.dart';
import 'package:goal_master/features/add_plan/domain/domain.dart';
import 'package:goal_master/features/add_plan/domain/services/plan_generator_service.dart';
import 'package:goal_master/features/add_plan/domain/usecases/create_plan_usecase.dart';
import 'package:goal_master/features/calendar/data/repositories/calendar_repository_hive_impl.dart';
import 'package:goal_master/features/calendar/domain/domain.dart';
import 'package:goal_master/features/calendar/domain/usecases/get_events_between.dart';
import 'package:goal_master/features/calendar/domain/usecases/todo_tasks/get_tasks_for_month.dart';
import 'package:goal_master/features/calendar/presentation/calendar_notifier.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:goal_master/core/domain/entities/entities.dart';
import 'package:goal_master/features/calendar/domain/usecases/todo_tasks/todo_tasks_usecases.dart';
import 'package:ai_features/ai_llm/domain/datasources/llm_datasource.dart';
import 'package:ai_features/ai_llm/data/datasources/cactus_llm_datasource.dart';
import 'package:ai_features/ai_llm/domain/usecases/generate_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async{

  await setupHiveBoxes();

  getIt.registerLazySingleton<NotificationService>(
        () => NotificationService(),
  );


  final planDatasource = getIt.registerSingleton<LocalPlanDatasource>(LocalPlanDataSourceMockImpl());

  final todoTaskRepository = getIt.registerSingleton<TodoTaskRepository>(TodoTaskRepositoryHiveImpl());

  getIt.registerSingletonAsync<SharedPreferences>(
        () async => await SharedPreferences.getInstance(),
  );

  //cactus dependencies
  final llmDatasource = getIt.registerSingleton<LlmDatasource>(CactusLlmDatasource());
  getIt.registerSingleton(GenerateText(llmDatasource));
  final planGeneratorService = getIt.registerSingleton<PlanGeneratorService>(PlanGeneratorCactusImpl(llmDatasource));
  final scheduleAlgorithm = getIt.registerSingleton<ScheduleAlgorithm>(BasicScheduleAlgorithmImpl());

  final calendarDatableRepository = getIt.registerSingleton<CalendarRepository>(CalendarRepositoryHiveImpl());
  final calendarEventRepository = getIt.registerSingleton<CalendarEventRepository>(CalendarEventRepositoryHiveImpl());
  final allCalendarRepository = getIt.registerSingleton<UnifiedEventAggregator>(UnifiedEventAggregator());


  final addTodoTask = getIt.registerSingleton<AddTodoTask>(AddTodoTask(todoTaskRepository));
  final updateTodoTask = getIt.registerSingleton<UpdateTodoTask>(UpdateTodoTask(todoTaskRepository));
  final removeTodoTask = getIt.registerSingleton<RemoveTodoTask>(RemoveTodoTask(todoTaskRepository));
  final getTasksForDay = getIt.registerSingleton<GetTasksForDay>(GetTasksForDay(todoTaskRepository));
  final getTasksBetween = getIt.registerSingleton<GetTasksBetween>(GetTasksBetween(todoTaskRepository));
  final getTasksForMonth = getIt.registerSingleton<GetTasksForMonth>(GetTasksForMonth(todoTaskRepository));

  final getEventsForDay = getIt.registerSingleton<GetEventsForDay>(GetEventsForDay(calendarDatableRepository,calendarEventRepository));
  final getEventsForMonth = getIt.registerSingleton<GetEventsForMonth>(GetEventsForMonth(calendarDatableRepository,calendarEventRepository));
  final getEventsBetween = getIt.registerSingleton<GetEventsBetween>(GetEventsBetween(calendarDatableRepository,calendarEventRepository));
  final addDatableEvent = getIt.registerSingleton<AddDatableEvent>(AddDatableEvent(calendarDatableRepository));
  final addCalendarEvent = getIt.registerSingleton<AddCalendarEvent>(AddCalendarEvent(calendarEventRepository));
  final updateDatableEvent = getIt.registerSingleton<UpdateDatableEvent>(UpdateDatableEvent(calendarDatableRepository));
  final updateCalendarEvent = getIt.registerSingleton<UpdateCalendarEvent>(UpdateCalendarEvent(calendarEventRepository));
  final removeEventUseCase = getIt.registerSingleton<RemoveEvent>(RemoveEvent(calendarDatableRepository,calendarEventRepository));
  final calendarNotifier = getIt.registerSingleton<CalendarNotifier>(CalendarNotifier(getEventsForDay: getEventsForDay,
      getEventsForMonth: getEventsForMonth,
      getEventsBetween: getEventsBetween,
      addDatableEvent: addDatableEvent,
      addCalendarEvent: addCalendarEvent,
      updateDatableEvent: updateDatableEvent,
      updateCalendarEvent: updateCalendarEvent,
      removeEventUseCase: removeEventUseCase,
      addTodoTask: addTodoTask,
      updateTodoTask: updateTodoTask,
      removeTodoTask: removeTodoTask,
      getTasksForDay: getTasksForDay,
      getTasksBetween: getTasksBetween,
      getTasksForMonth: getTasksForMonth
  ));

  final planRepository = getIt.registerSingleton<PlanRepository>(PlanRepositoryHiveImpl(getIt<Box<Plan>>(), calendarNotifier));

  getIt.registerSingleton<CreatePlanUseCase>(CreatePlanUseCase(
      scheduleAlgorithm: scheduleAlgorithm,
      planRepository: planRepository,
      taskRepository: todoTaskRepository,
      generatorService: planGeneratorService,
      unifiedEventAggregator: allCalendarRepository));


}

Future<void> setupHiveBoxes() async{
  final datableEventBox = await Hive.openBox<DatableEvent>('datableEvents');
  final calendarEventBox = await Hive.openBox<CalendarEvent>("calendarEvents");
  final planBox = await Hive.openBox<Plan>("plans");
  final todoTaskBox = await Hive.openBox<TodoTask>("todoTasks");

  getIt.registerSingleton<Box<DatableEvent>>(datableEventBox);
  getIt.registerSingleton<Box<CalendarEvent>>(calendarEventBox);
  getIt.registerSingleton<Box<Plan>>(planBox);
  getIt.registerSingleton<Box<TodoTask>>(todoTaskBox);
}