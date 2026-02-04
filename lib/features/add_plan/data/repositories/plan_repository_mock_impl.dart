import 'package:goal_master/features/add_plan/domain/datasources/local_plan_datasource.dart';
import 'package:goal_master/features/add_plan/domain/repositories/plan_repository.dart';
import '../../domain/entities/plan.dart';

class PlanRepositoryMockImpl implements PlanRepository {
  final LocalPlanDatasource _localDataSource;

  PlanRepositoryMockImpl(this._localDataSource);

  @override
  Future<void> addPlan(Plan plan) async {
    await _localDataSource.savePlan(plan);
  }

  @override
  Future<List<Plan>> getAllPlans() async {
    return await _localDataSource.getAllPlans();
  }

  @override
  Future<void> deletePlan(String id) {
    // TODO: implement deletePlan
    throw UnimplementedError();
  }

  @override
  Future<Plan?> getPlanById(String id) {
    // TODO: implement getPlanById
    throw UnimplementedError();
  }

  @override
  Future<void> updatePlan(Plan plan) {
    // TODO: implement updatePlan
    throw UnimplementedError();
  }
}