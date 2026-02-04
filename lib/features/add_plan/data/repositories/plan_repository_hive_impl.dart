import 'package:goal_master/app/di/di.dart';
import 'package:goal_master/features/calendar/presentation/calendar_notifier.dart';
import 'package:hive/hive.dart';
import 'package:goal_master/features/add_plan/domain/entities/plan.dart';
import 'package:goal_master/features/add_plan/domain/repositories/plan_repository.dart';

class PlanRepositoryHiveImpl implements PlanRepository {
  final Box<Plan> _box;
  final CalendarNotifier _calendarNotifier;

  PlanRepositoryHiveImpl(this._box, this._calendarNotifier);


  @override
  Future<void> addPlan(Plan plan) async {
    await _box.put(plan.id, plan);
    _calendarNotifier.loadBetween(plan.startDate, plan.endDate);
  }

  @override
  Future<void> updatePlan(Plan plan) async {
    await _box.put(plan.id, plan);
    _calendarNotifier.loadBetween(plan.startDate, plan.endDate);
  }

  @override
  Future<void> deletePlan(String id) async {
    await _box.delete(id);
  }

  @override
  Future<Plan?> getPlanById(String id) async {
    return _box.get(id);
  }

  @override
  Future<List<Plan>> getAllPlans() async {
    return _box.values.toList();
  }
}