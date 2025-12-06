import 'package:intl/intl.dart';

String formatDate(
    {required String date, String format = "yyyy MMMM dd  hh:mm a"}) {
  // return;
  DateTime? dateTime = DateTime.tryParse(date);
  if (dateTime != null) {
    return DateFormat(format).format(dateTime).toString();
  }
  return "";
}

String changeDateTimeToString(
    {required DateTime date, String format = "yyyy MMMM dd"}) {
  // return;

  return DateFormat(format).format(date).toString();
}
