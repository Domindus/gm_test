import '../entities/plan.dart';

abstract class LocalPlanDatasource{

  Future<void> savePlan(Plan plan);
  Future<List<Plan>> getAllPlans();
}