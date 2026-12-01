import 'package:intl/intl.dart';

/// Numbers in the UI always use Latin digits with grouping (a design
/// decision that also applies to the Arabic UI).
final _grouped = NumberFormat.decimalPattern('en');

String formatInt(int value) => _grouped.format(value);

/// Seconds with one decimal, e.g. "7.0".
String formatSeconds(Duration d) =>
    (d.inMilliseconds / 1000).toStringAsFixed(1);
