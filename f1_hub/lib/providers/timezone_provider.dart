import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppTimezone {
  local('Local', null),
  ist('IST', 'Asia/Kolkata'),
  et('ET', 'America/New_York'),
  gmt('GMT', 'UTC'),
  cet('CET', 'Europe/Paris');

  final String displayName;
  final String? tzName;

  const AppTimezone(this.displayName, this.tzName);
}

class TimezoneNotifier extends Notifier<AppTimezone> {
  @override
  AppTimezone build() => AppTimezone.local;

  void setTimezone(AppTimezone timezone) {
    state = timezone;
  }
}

final timezoneProvider = NotifierProvider<TimezoneNotifier, AppTimezone>(() {
  return TimezoneNotifier();
});
