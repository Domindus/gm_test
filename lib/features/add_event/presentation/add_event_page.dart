import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:goal_master/features/add_event/data/repositories/calendar_event_repository_mock_impl.dart';
import 'package:goal_master/features/add_event/domain/entities/calendar_event.dart';
import 'package:goal_master/features/add_event/domain/repositories/calendar_event_repository.dart';
import 'package:goal_master/features/add_event/presentation/widgets/calendar_event_tile.dart';
import 'package:uuid/uuid.dart';

class AddEventPage extends StatefulWidget {
  final CalendarEventRepository repository;

  // Принимаем опциональную реализацию; по умолчанию используем getIt.
  AddEventPage({super.key, CalendarEventRepository? repository})
      : repository = repository ?? GetIt.instance<CalendarEventRepository>();

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final TextEditingController _titleController = TextEditingController();
  DateTime _selectedDateTime = DateTime.now();
  DateTime _now = DateTime.now();

  bool _isLoading = false;
  List<CalendarEvent> _events = [];

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  //region Events

  Future<void> _loadEvents() async {
    setState(() { _isLoading = true; });
    final events = await widget.repository.getAllEvents();
    setState(() {
      _events = events;
      _isLoading = false;
    });
  }

  Future<void> _addEvent() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название события')),
      );
      return;
    }

    setState(() { _isLoading = true; });
    final id = const Uuid().v4();
    final event = CalendarEvent(id: id, title: title, dateTime: _selectedDateTime);
    await widget.repository.addEvent(event);
    _titleController.clear();
    await _loadEvents();
  }
  //endregion



  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );

    if (time == null) return;


    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      _selectedDateTime = selected;
    });
  }


//region UI_widgets
  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Widget _buildForm() {
    final timeOfDay = TimeOfDay.fromDateTime(_selectedDateTime);
    final formattedTime = timeOfDay.format(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Название события',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text('Время: $formattedTime'),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _pickDateTime,
              child: const Text('Выбрать время'),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _isLoading ? null : _addEvent,
              child: const Text('Добавить'),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_events.isEmpty) {
      return const Center(child: Text('Событий пока нет'));
    }
    return ListView.separated(
      itemCount: _events.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final event = _events[index];
        return CalendarEventTile(calendarEvent: event);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Добавить событие'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _buildForm(),
            const SizedBox(height: 12),
            const Divider(),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }
//endregion

}
