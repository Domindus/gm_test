import 'package:flutter/material.dart';
import 'package:goal_master/features/add_event/domain/entities/entities.dart';

class CalendarEventTile extends StatelessWidget {
  final CalendarEvent calendarEvent;

  const CalendarEventTile({Key? key, required this.calendarEvent}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(calendarEvent.dateTime);
    final formattedTime = time.format(context);
    final date = "${calendarEvent.dateTime.day.toString().padLeft(2,'0')}.${calendarEvent.dateTime.month.toString().padLeft(2,'0')}.${calendarEvent.dateTime.year}";

    return ListTile(
      leading: const Icon(Icons.event),
      title: Text(calendarEvent.title),
      subtitle: Text('$date • $formattedTime'),
    );
  }
}