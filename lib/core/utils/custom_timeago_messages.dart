import 'package:timeago/timeago.dart' as timeago;

class CustomEnglishMessages implements timeago.LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => 'in';
  @override
  String suffixAgo() => 'ago';
  @override
  String suffixFromNow() => '';
  @override
  String lessThanOneMinute(int seconds) => '$seconds sec';
  @override
  String aboutAMinute(int minutes) => '1 min';
  @override
  String minutes(int minutes) => '$minutes min';
  @override
  String aboutAnHour(int minutes) => '1 h';
  @override
  String hours(int hours) => '$hours h';
  @override
  String aDay(int hours) => '1 d';

  @override
  String days(int days) {
    if (days >= 7 && days < 30) {
      final weeks = (days / 7).floor();
      return weeks == 1 ? '1 week' : '$weeks w';
    }
    return '$days d';
  }

  @override
  String aboutAMonth(int days) => '1 m';
  @override
  String months(int months) => '$months m';
  @override
  String aboutAYear(int year) => '1 y';
  @override
  String years(int years) => '$years y';
  @override
  String wordSeparator() => ' ';
}
