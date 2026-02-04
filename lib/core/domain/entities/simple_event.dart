abstract class SimpleEvent {
  final String id;
  final String title;

  String getInfo();

  DateTime get startTime;
  DateTime get endTime;

  const SimpleEvent({required this.id, required this.title});
}