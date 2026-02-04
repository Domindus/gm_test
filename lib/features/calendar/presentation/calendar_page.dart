import 'package:flutter/material.dart';
import 'package:goal_master/app/di/di.dart';
import 'package:goal_master/core/domain/entities/datable_event.dart';
import 'package:goal_master/core/domain/entities/simple_event.dart';
import 'package:goal_master/core/domain/entities/todo_task.dart';
import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:uuid/uuid.dart';
import 'calendar_notifier.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late final CalendarNotifier notifier;

  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    notifier = getIt<CalendarNotifier>();

    notifier.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    notifier.loadMonth(DateTime.now());

    Future.microtask(() => _loadInitialData());
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      await notifier.loadMonth(DateTime.now());
      await notifier.loadDay(_selectedDay);
    } catch (e, stack) {
      debugPrint('Calendar loading error: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Calendar loading error: $e'),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showEventDialog({SimpleEvent? initialEvent}) async {
    final isEdit = initialEvent != null;
    final titleController = TextEditingController(text: initialEvent?.title ?? '');
    DateTime startTime = initialEvent != null
        ? (initialEvent is DatableEvent
        ? initialEvent.startTime
        : (initialEvent as CalendarEvent).dateTime)
        : _selectedDay.add(Duration(
      hours: DateTime.now().hour,
      minutes: DateTime.now().minute,
    ));

    DateTime endTime = initialEvent is DatableEvent
        ? initialEvent.endTime
        : startTime.add(const Duration(hours: 1));
    bool isDurable = initialEvent is DatableEvent;
    bool isCompleted = initialEvent is TodoTask ? initialEvent.isCompleted : false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            bool canSave = titleController.text.trim().isNotEmpty &&
                (!isDurable || endTime.isAfter(startTime));

            return AlertDialog(
              title: Text(isEdit ? 'Edit Event' : 'Add Event'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Event Title',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setDialogState(() {}),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Text('Start: '),
                        Text(_format(startTime)),
                        const Spacer(),
                        TextButton(
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(startTime),
                            );
                            if (time != null) {
                              setDialogState(() {
                                startTime = DateTime(
                                  _selectedDay.year,
                                  _selectedDay.month,
                                  _selectedDay.day,
                                  time.hour,
                                  time.minute,
                                );
                                if (endTime.isBefore(startTime)) {
                                  endTime = startTime.add(const Duration(hours: 1));
                                }
                              });
                            }
                          },
                          child: const Text('Change'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    if (isDurable) ...[
                      Row(
                        children: [
                          const Text('End: '),
                          Text(_format(endTime)),
                          const Spacer(),
                          TextButton(
                            onPressed: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.fromDateTime(endTime),
                              );
                              if (time != null) {
                                setDialogState(() {
                                  endTime = DateTime(
                                    _selectedDay.year,
                                    _selectedDay.month,
                                    _selectedDay.day,
                                    time.hour,
                                    time.minute,
                                  );
                                });
                              }
                            },
                            child: const Text('Change'),
                          ),
                        ],
                      ),
                      if (endTime.isBefore(startTime))
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'End time cannot be before start time',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],

                    if (initialEvent is TodoTask)
                      CheckboxListTile(
                        title: const Text('Completed'),
                        value: isCompleted,
                        onChanged: (v) => setDialogState(() => isCompleted = v!),
                      ),

                    if (!isEdit)
                      CheckboxListTile(
                        title: const Text('Durable Event'),
                        value: isDurable,
                        onChanged: (v) {
                          setDialogState(() {
                            isDurable = v!;
                            if (isDurable && endTime.isBefore(startTime)) {
                              endTime = startTime.add(const Duration(hours: 1));
                            }
                          });
                        },
                      ),
                  ],
                ),
              ),
              actions: [
                if (isEdit)
                  TextButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Event'),
                          content: const Text('Are you sure you want to delete this event?'),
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
                        try {

                          if(initialEvent is TodoTask){
                            await notifier.removeTodoTask(initialEvent.id);
                            await notifier.loadMonth(_selectedDay);//по логике эта строчка лишняя,
                            // но возможно в прошлой возникает ошкибка из-за неправильного отображения таски и она выполняется не до конца
                          }
                          else{
                            await notifier.removeEvent(initialEvent.id);//тут возможно нужны улучшения полиморфизма
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Event deleted')),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        }
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: canSave
                      ? () async {
                    final title = titleController.text.trim();
                    try {
                      if (isEdit) {
                        if (initialEvent is TodoTask) {
                          final updated = TodoTask(
                            id: initialEvent.id,
                            title: title,
                            startTime: startTime,
                            endTime: endTime,
                            isCompleted: isCompleted,
                            planId: initialEvent.planId,
                            duration: initialEvent.duration,
                            repeat: initialEvent.repeat,
                          );
                          await notifier.updateTodo(updated);
                        } else if (initialEvent is DatableEvent) {
                          final updated = DatableEvent(
                            id: initialEvent.id,
                            title: title,
                            startTime: startTime,
                            endTime: endTime,
                          );
                          await notifier.updateDatable(updated);
                        } else if (initialEvent is CalendarEvent) {
                          final updated = CalendarEvent(
                            id: initialEvent.id,
                            title: title,
                            dateTime: startTime,
                          );
                          await notifier.updateCalendar(updated);
                        }
                      } else {
                        final id = const Uuid().v4();
                        if (isDurable) {
                          final event = DatableEvent(
                            id: id,
                            title: title,
                            startTime: startTime,
                            endTime: endTime,
                          );
                          await notifier.addDatable(event);
                        } else {
                          final event = CalendarEvent(
                            id: id,
                            title: title,
                            dateTime: startTime,
                          );
                          await notifier.addCalendar(event);
                        }
                      }

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(isEdit ? 'Event updated' : 'Event added')),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                    Navigator.pop(context);
                  }
                      : null,
                  child: Text(isEdit ? 'Save' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<SimpleEvent> selectedEvents = notifier.eventsOf(_selectedDay);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TableCalendar<SimpleEvent>(
              firstDay: DateTime.utc(2000, 1, 1),
              lastDay: DateTime.utc(2100, 12, 31),
              focusedDay: _focusedDay,
              startingDayOfWeek: StartingDayOfWeek.monday,
              selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
              calendarFormat: CalendarFormat.month,
              eventLoader: notifier.eventsOf,
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
                notifier.loadDay(selected);
              },
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.blue.shade300,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: const TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Events on ${_selectedDay.toString().split(' ')[0]}:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                children: [
                  Expanded(
                    child: selectedEvents.isEmpty
                        ? Center(
                      child: Text(
                        'No events for this day',
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: Colors.grey),
                      ),
                    )
                        : ListView.builder(
                      itemCount: selectedEvents.length,
                      itemBuilder: (context, i) {
                        final e = selectedEvents[i];
                        return Card(
                          child: ListTile(
                            title: Text(e.title),
                            trailing: Text(
                              e.getInfo(),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            onTap: () => _showEventDialog(initialEvent: e),
                          ),
                        );
                      },
                    ),
                  ),
                  if (!_isLoading)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: ElevatedButton.icon(
                        onPressed: () => _showEventDialog(),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Event'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _format(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}