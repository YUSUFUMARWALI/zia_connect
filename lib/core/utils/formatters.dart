import 'package:intl/intl.dart';

/// Date and time helpers.
///
/// Times are shown in the device time zone, which is West Africa Time (UTC+1)
/// for passengers at Zamfara International Airport.
class AppFormatters {
  AppFormatters._();

  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _dayMonth = DateFormat('d MMM');
  static final DateFormat _fullDate = DateFormat('d MMM yyyy');
  static final DateFormat _dateTime = DateFormat('d MMM yyyy, HH:mm');
  static final NumberFormat _money = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 0,
  );

  static String time(DateTime value) => _time.format(value.toLocal());

  static String dayMonth(DateTime value) => _dayMonth.format(value.toLocal());

  static String date(DateTime value) => _fullDate.format(value.toLocal());

  static String dateTime(DateTime value) => _dateTime.format(value.toLocal());

  static String reference(String prefix, DateTime now) {
    final stamp = DateFormat('yyMMddHHmm').format(now.toLocal());
    return '$prefix-$stamp';
  }

  static String money(num amount) => _money.format(amount);

  static String duration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    if (hours <= 0) return '${minutes}m';
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }
}
