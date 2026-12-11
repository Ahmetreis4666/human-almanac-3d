// Validates AnatomyTerms.lookup against the real skeleton mesh/node names.
// Usage: dart run tool/check_terms.dart  (requires tool/skeleton_names.txt)
import 'dart:io';

import 'package:human_almanac_3d/core/data/anatomy_terms.dart';

void main() {
  final file = File('tool/skeleton_names.txt');
  if (!file.existsSync()) {
    stdout.writeln('tool/skeleton_names.txt missing — generate it first.');
    exit(1);
  }
  final names = file
      .readAsLinesSync()
      .where((l) => l.trim().isNotEmpty)
      .toSet()
      .toList();

  var found = 0;
  final misses = <String>[];
  for (final name in names) {
    final term = AnatomyTerms.lookup(name);
    if (term == null) {
      misses.add(name);
    } else {
      found++;
    }
  }
  stdout.writeln('Coverage: $found/${names.length} '
      '(${(found * 100 / names.length).toStringAsFixed(0)}%)');
  if (misses.isNotEmpty) {
    stdout.writeln('MISSES (${misses.length}): ${misses.take(30).join(', ')}');
  }

  // Spot-check some canonical outputs.
  for (final sample in [
    'left_zygomatic_bone',
    'right_tenth_rib',
    'left_hip_bone',
    'left_femur',
    'eighth_thoracic_vertebra',
    'distal_phalanx_of_left_big_toe',
    'body_of_sternum',
    'fifth_metacarpal_bone',
  ]) {
    final t = AnatomyTerms.lookup(sample);
    stdout.writeln(
        '$sample => ${t == null ? 'NULL' : '${t.tr} | ${t.en} | ${t.la}'}');
  }
}
