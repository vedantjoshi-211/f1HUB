import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../providers/timezone_provider.dart';

/// Returns the current UTC time for the app.
DateTime getAppNow() {
  return DateTime.now().toUtc();
}

/// Parses an ISO8601 string (UTC) and returns a UTC DateTime
DateTime? parseToUtc(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    return DateTime.parse(raw).toUtc();
  } catch (_) {
    return null;
  }
}

/// Formats a UTC DateTime to the specified timezone
String formatDateTimeInZone(DateTime utcDate, AppTimezone timezone, String formatString) {
  final formatter = DateFormat(formatString);
  
  if (timezone == AppTimezone.local || timezone.tzName == null) {
    return formatter.format(utcDate.toLocal());
  }

  try {
    final location = tz.getLocation(timezone.tzName!);
    final tzDate = tz.TZDateTime.from(utcDate, location);
    return formatter.format(tzDate);
  } catch (e) {
    // Fallback to local if timezone is not found
    return formatter.format(utcDate.toLocal());
  }
}
