import '../entities/plan.dart';

abstract class PlanRepository {
   Future<void> addPlan(Plan plan);
   Future<void> updatePlan(Plan plan);
   Future<void> deletePlan(String id);
   Future<Plan?> getPlanById(String id);
   Future<List<Plan>> getAllPlans();
}