import 'dart:math';

import 'package:intl/intl.dart';

/// Utilities for IDR currency, Indonesian dates, durations, and PNR codes.
abstract final class Formatters {
  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String formatIdr(int amount) {
    return _idrFormat.format(amount);
  }

  static String formatCompactIdr(int amount) {
    if (amount >= 1000000) {
      final jt = amount / 1000000;
      return 'Rp ${jt.toStringAsFixed(jt.truncateToDouble() == jt ? 0 : 1)} jt';
    }
    if (amount >= 1000) {
      return 'Rp ${(amount / 1000).round()} rb';
    }
    return formatIdr(amount);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('EEE, d MMM yyyy', 'id_ID').format(date);
  }

  static String formatDateDayMonth(DateTime date) {
    return DateFormat('d MMM', 'id_ID').format(date);
  }

  static String formatWeekdayShort(DateTime date) {
    return DateFormat('EEE', 'id_ID').format(date);
  }

  static String formatDateLong(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(date);
  }

  static String formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}j';
    return '${hours}j ${mins}m';
  }

  static String formatCountdown(int totalSeconds) {
    final clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final mins = (clamped ~/ 60).toString().padLeft(2, '0');
    final secs = (clamped % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  /// Generates a 6-character alphanumeric PNR booking code (e.g., TRV8K2).
  static String generatePnrCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  /// Generates a realistic mock Virtual Account or transaction reference number.
  static String generateMockPaymentNumber(String prefix) {
    final rand = Random();
    final digits = List.generate(10, (_) => rand.nextInt(10)).join();
    return '$prefix$digits';
  }
}
