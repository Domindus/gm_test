import 'package:flutter/material.dart';
import 'package:goal_master/app/di/di.dart';
import 'package:goal_master/core/domain/repositories/todo_task_repository.dart';
import 'package:goal_master/features/add_plan/domain/entities/plan.dart';
import 'package:goal_master/features/add_plan/domain/repositories/plan_repository.dart';
import 'package:goal_master/features/add_plan/domain/usecases/create_plan_usecase.dart';
import 'package:goal_master/features/add_plan/presentation/widgets/widgets.dart';
import 'package:goal_master/features/calendar/presentation/calendar_notifier.dart';
import 'package:collection/collection.dart';

class AddPlanPage extends StatefulWidget {
  const AddPlanPage({super.key});

  @override
  State<AddPlanPage> createState() => _AddPlanPageState();
}

class _AddPlanPageState extends State<AddPlanPage> {
  final _goalController = TextEditingController();
  final _experienceController = TextEditingController();
  double _timePercentage = 50;
  String _selectedIntensity = 'Normal';
  bool _isLoading = false;

  late final CreatePlanUseCase _createPlanUseCase;
  late final PlanRepository _planRepository;
  late final TodoTaskRepository _taskRepository;
  late final CalendarNotifier _calendarNotifier;

  List<Plan> _allPlans = [];

  @override
  void initState() {
    super.initState();
    _createPlanUseCase = getIt<CreatePlanUseCase>();
    _planRepository = getIt<PlanRepository>();
    _taskRepository = getIt<TodoTaskRepository>();
    _calendarNotifier = getIt<CalendarNotifier>();
    _loadAllPlans();
  }

  Future<void> _loadAllPlans() async {
    setState(() => _isLoading = true);

    try {
      final plans = await _planRepository.getAllPlans();
      setState(() => _allPlans = plans);
    } catch (e) {
      debugPrint('Error loading plans: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generatePlan() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final input = {
        'goal': _goalController.text.trim(),
        'age': 21,
        'budget': _selectedIntensity,
        'experience': _experienceController.text.trim(),
        'week': 1,
        'availability': _timePercentage,
        'intensity': _selectedIntensity,
        'completed_tasks': [],
        'previous_week_average_complexity': 0,
      };

      final plan = await _createPlanUseCase(input);

      setState(() {
        _allPlans.add(plan);
      });

      _calendarNotifier.loadMonth(DateTime.now());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Plan created: ${plan.title}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Generation failed: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }


  Future<void> _deletePlan(Plan plan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Plan'),
        content: Text('Are you sure you want to delete "${plan.title}" and all its tasks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);

      try {
        await _taskRepository.deleteTasksByPlanId(plan.id);
        await _planRepository.deletePlan(plan.id);

        setState(() {
          _allPlans.removeWhere((p) => p.id == plan.id);
        });


        await _calendarNotifier.loadMonth(DateTime.now());

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Plan and tasks deleted')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting plan: $e')),
          );
        }
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showPlanDetails(Plan plan) async {
    final tasks = await _taskRepository.getTasksByPlanId(plan.id);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(plan.title),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Goal: ${plan.title}'),
              Text('Week: ${plan.startDate.day}/${plan.startDate.month} - ${plan.endDate.day}/${plan.endDate.month}'),
              Text('Tasks (${tasks.length}):'),
              const SizedBox(height: 8),
              if (tasks.isEmpty)
                const Text('No tasks yet', style: TextStyle(color: Colors.grey)),
              ...tasks.map((t) => ListTile(
                title: Text(t.title),
                subtitle: t.content != null ? Text(t.content!) : null,
                dense: true,
              )),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _deletePlan(plan);
                },
                icon: const Icon(Icons.delete, color: Colors.red),
                label: const Text('Delete Plan', style: TextStyle(color: Colors.red)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.withOpacity(0.1)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Plan')),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                PlanGoalField(controller: _goalController),
                const SizedBox(height: 16),
                ExperienceField(controller: _experienceController),
                const SizedBox(height: 16),
                AvailableTimeSlider(
                  value: _timePercentage,
                  onChanged: (v) => setState(() => _timePercentage = v),
                ),
                const SizedBox(height: 16),
                IntensityPicker(
                  value: _selectedIntensity,
                  onChanged: (v) => setState(() => _selectedIntensity = v ?? 'Normal'),
                ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _generatePlan,
                    child: const Text('Generate Plan'),
                  ),
                ),
                const SizedBox(height: 32),
                if (_allPlans.isNotEmpty) ...[
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    'Existing Plans (${_allPlans.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  ..._allPlans.map((plan) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: Text(plan.title),
                      subtitle: Text(
                        '${plan.startDate.day}/${plan.startDate.month} - ${plan.endDate.day}/${plan.endDate.month}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deletePlan(plan),
                      ),
                      onTap: () => _showPlanDetails(plan),
                    ),
                  )),
                ],
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Generating Plan...',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}