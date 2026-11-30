import 'package:intl/intl.dart';

import '../../features/session/models/remote_config.dart';
import '../../l10n/app_localizations.dart';

/// Number, money, date and duration formatting that follows the app language.
class Fmt {
  Fmt._();

  /// Arabic is formatted with Latin digits (the usual choice in the Gulf and for field work); the date words stay Arabic.
  static String _l(String locale) => locale == 'ar' ? 'ar_AE' : locale;

  /// flutter_localizations switches some Arabic date formats to native digits; this keeps them Latin.
  static DateFormat _f(DateFormat f) => f..useNativeDigits = false;

  /// `1,234.50` with the currency of the company (`config.company.currency`: symbol, position, decimals).
  static String money(double amount, CurrencyConfig currency, {String locale = 'en'}) {
    final pattern = currency.decimals <= 0 ? '#,##0' : '#,##0.${'0' * currency.decimals}';
    final number = NumberFormat(pattern, _l(locale)).format(amount);
    final symbol = currency.symbol;
    return currency.before ? '$symbol$number' : '$number $symbol';
  }

  /// Quantities: `2`, `2.5`.
  static String qty(double q, {String locale = 'en'}) {
    final isInt = q == q.roundToDouble();
    return NumberFormat(isInt ? '#,##0' : '#,##0.##', _l(locale)).format(q);
  }

  /// `HH:MM:SS` (or `MM:SS` below one hour is avoided: always hours, so the width never jumps).
  static String clock(Duration d) {
    final total = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(h)}:${two(m)}:${two(s)}';
  }

  /// `1 h 25 min` / `45 min` in the current language.
  static String minutes(int minutes, AppLocalizations l10n) {
    if (minutes < 60) return l10n.durationMinutes(minutes);
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? l10n.durationHours(h) : l10n.durationHoursMinutes(h, m);
  }

  static String duration(Duration d, AppLocalizations l10n) => minutes((d.inSeconds / 60).round(), l10n);

  static String time(DateTime t, String locale) => _f(DateFormat.jm(_l(locale))).format(t.toLocal());

  static String timeRange(DateTime start, DateTime? end, String locale) {
    final s = _f(DateFormat.jm(_l(locale))).format(start.toLocal());
    if (end == null) return s;
    return '$s - ${_f(DateFormat.jm(_l(locale))).format(end.toLocal())}';
  }

  static String dateTime(DateTime t, String locale) => _f(DateFormat.yMMMd(_l(locale)).add_jm()).format(t.toLocal());

  static String date(DateTime t, String locale) => _f(DateFormat.yMMMEd(_l(locale))).format(t.toLocal());

  static String shortDate(DateTime t, String locale) => _f(DateFormat.MMMd(_l(locale))).format(t.toLocal());

  /// `Today`, `Tomorrow`, or the date.
  static String dayLabel(DateTime t, AppLocalizations l10n, String locale, {DateTime? now}) {
    final today = DateTime(( now ?? DateTime.now()).year, (now ?? DateTime.now()).month, (now ?? DateTime.now()).day);
    final local = t.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return l10n.today;
    if (diff == 1) return l10n.tomorrow;
    if (diff == -1) return l10n.yesterday;
    return _f(DateFormat.MMMEd(_l(locale))).format(local);
  }

  /// Distance: `850 m` / `3.2 km`.
  static String distanceKm(double km, AppLocalizations l10n, String locale) {
    if (km < 1) return l10n.distanceMeters((km * 1000).round().toString());
    return l10n.distanceKilometers(NumberFormat('#,##0.#', _l(locale)).format(km));
  }

  static String relative(DateTime t, AppLocalizations l10n, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(t.toLocal());
    if (diff.inSeconds < 90) return l10n.justNow;
    if (diff.inMinutes < 60) return l10n.minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.hoursAgo(diff.inHours);
    return l10n.daysAgo(diff.inDays);
  }
}
