const List<String> _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _monthsShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "September 2025"
String monthYear(DateTime date) => '${_months[date.month - 1]} ${date.year}';

/// "Sep 20, 2025"
String shortDate(DateTime date) =>
    '${_monthsShort[date.month - 1]} ${date.day}, ${date.year}';

/// "8:29 PM"
String clockLabel(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $suffix';
}

/// "Sep 20, 2025 · 8:29 PM"
String dateTimeLabel(DateTime date) =>
    '${shortDate(date)} · ${clockLabel(date)}';
