import '../models/planet_state.dart';

String formatResourceAmount(MapEntry<ResourceType, double> entry) {
  return formatSI(entry.value, unit: 'g');
}

String formatScaled(
  double value, {
  required List<String> suffixes,
}) {
  if (!value.isFinite) return '0';

  var scaled = value.abs();
  var suffixIndex = 0;

  while (scaled >= 1000 && suffixIndex < suffixes.length - 1) {
    scaled /= 1000;
    suffixIndex++;
  }

  final formatted = scaled.toStringAsFixed(3);
  final trimmed = formatted.replaceFirst(RegExp(r'\.?0+$'), '');
  final sign = value < 0 ? '-' : '';

  return '$sign$trimmed ${suffixes[suffixIndex]}';
}

String formatCredits(
  double value, {
  required String trillion,
  required String quadrillion,
  required String quintillion,
  required String sextillion,
  required String septillion,
}) {
  return formatScaled(
    value,
    suffixes: [
      trillion,
      quadrillion,
      quintillion,
      sextillion,
      septillion,
    ],
  );
}

String formatPopulation(
  double value, {
  required String billion,
  required String trillion,
  required String quadrillion,
  required String quintillion,
  required String sextillion,
}) {
  return formatScaled(
    value,
    suffixes: [
      billion,
      trillion,
      quadrillion,
      quintillion,
      sextillion,
    ],
  );
}

String formatSI(double value, {String unit = ''}) {
  if (!value.isFinite) return '0 $unit'.trim();

  const prefixes = ['T', 'P', 'E', 'Z', 'Y'];

  var scaled = value.abs();
  var prefixIndex = 0;

  while (scaled >= 1000 && prefixIndex < prefixes.length - 1) {
    scaled /= 1000;
    prefixIndex++;
  }

  final formatted = scaled.toStringAsFixed(3).replaceFirst(
        RegExp(r'\.?0+$'),
        '',
      );

  final sign = value < 0 ? '-' : '';

  return '$sign$formatted ${prefixes[prefixIndex]}$unit'.trim();
}

String formatEnergy(double value) {
  return formatRate(value, unit: 'W');
}

String formatAdministration(double value) {
  return formatRate(value);
}

String formatPercentage(double value) {
  return '${(value * 100).toStringAsFixed(1)}%';
}

String formatDuration(Duration d) {
  final totalSecs = d.inSeconds;
  final hours = totalSecs ~/ 3600;
  final mins = (totalSecs % 3600) ~/ 60;
  final secs = totalSecs % 60;
  if (hours > 0) {
    return '${hours}h ${mins.toString().padLeft(2, '0')}m ${secs.toString().padLeft(2, '0')}s';
  }
  if (mins > 0) {
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }
  return '${secs}s';
}

String formatRate(double value, {String unit = ''}) {
  if (!value.isFinite) return '0 $unit'.trim();

  const prefixes = ['T', 'P', 'E', 'Z', 'Y'];

  var scaled = value.abs();
  var prefixIndex = 0;

  while (scaled >= 1000 && prefixIndex < prefixes.length - 1) {
    scaled /= 1000;
    prefixIndex++;
  }

  final formatted = scaled.toStringAsFixed(3).replaceFirst(
    RegExp(r'\.?0+$'),
    '',
  );

  final sign = value > 0 ? '+' : value < 0 ? '-' : '';

  return '$sign$formatted ${prefixes[prefixIndex]}$unit'.trim();
}

String _withSignedPrefix(String formatted, double value) {
  if (!value.isFinite || value == 0) return formatted;
  final sign = value > 0 ? '+' : '-';
  if (formatted.startsWith('+') || formatted.startsWith('-')) {
    return formatted;
  }
  return '$sign$formatted';
}

String formatCreditsPerHour(
  double value, {
  required String trillion,
  required String quadrillion,
  required String quintillion,
  required String sextillion,
  required String septillion,
}) {
  final base = formatCredits(
    value,
    trillion: trillion,
    quadrillion: quadrillion,
    quintillion: quintillion,
    sextillion: sextillion,
    septillion: septillion,
  );
  return '${_withSignedPrefix(base, value)}/h';
}

String formatPopulationPerHour(
  double value, {
  required String billion,
  required String trillion,
  required String quadrillion,
  required String quintillion,
  required String sextillion,
}) {
  final base = formatPopulation(
    value,
    billion: billion,
    trillion: trillion,
    quadrillion: quadrillion,
    quintillion: quintillion,
    sextillion: sextillion,
  );
  return '${_withSignedPrefix(base, value)}/h';
}