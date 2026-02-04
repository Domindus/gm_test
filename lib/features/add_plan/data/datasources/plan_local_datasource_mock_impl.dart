import 'package:goal_master/features/add_plan/domain/entities/plan.dart';
import '../../domain/datasources/local_plan_datasource.dart';

class LocalPlanDataSourceMockImpl implements LocalPlanDatasource{
  final List<Plan> _plans = [];

  @override
  Future<void> savePlan(Plan plan) async {
    _plans.add(plan);
  }

  @override
  Future<List<Plan>> getAllPlans() async {
    return _plans;
  }
}