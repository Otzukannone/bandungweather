/// The one main data type of the app (used for Create, Read, Update, Delete).
class NotificationRule {
  String name;
  String location;
  List<String> conditions;
  DateTime startDate;
  String duration;

  NotificationRule({
    required this.name,
    required this.location,
    required this.conditions,
    required this.startDate,
    required this.duration,
  });
}

/// Turns a date into text, for example: 20 Okt 2026
String formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
