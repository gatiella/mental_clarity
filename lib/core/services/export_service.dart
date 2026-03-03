import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

import 'database_service.dart';

class ExportService {
  static Future<void> exportAllDataToCsv() async {
    final db = DatabaseService.instance;
    final dir = await getTemporaryDirectory();
    final timestamp = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());

    // Sleep
    final sleepRows = await db.select(db.sleepEntries).get();
    final sleepCsv = const ListToCsvConverter().convert([
      ['Date', 'Bedtime', 'Wake Time', 'Duration (hours)', 'Quality', 'From Health'],
      ...sleepRows.map((r) => [
        DateFormat('yyyy-MM-dd').format(r.bedtime),
        DateFormat('HH:mm').format(r.bedtime),
        DateFormat('HH:mm').format(r.wakeTime),
        (r.wakeTime.difference(r.bedtime).inMinutes / 60).toStringAsFixed(1),
        r.qualityScore,
        r.fromHealthKit,
      ]),
    ]);
    final sleepFile = File('${dir.path}/sleep_$timestamp.csv');
    await sleepFile.writeAsString(sleepCsv);

    // Stress
    final stressRows = await db.select(db.stressEntries).get();
    final stressCsv = const ListToCsvConverter().convert([
      ['Date', 'Level', 'Notes', 'HRV (ms)'],
      ...stressRows.map((r) => [
        DateFormat('yyyy-MM-dd HH:mm').format(r.date),
        r.level,
        r.notes ?? '',
        r.hrvMs ?? '',
      ]),
    ]);
    final stressFile = File('${dir.path}/stress_$timestamp.csv');
    await stressFile.writeAsString(stressCsv);

    // Focus
    final focusRows = await db.select(db.focusSessions).get();
    final focusCsv = const ListToCsvConverter().convert([
      ['Date', 'Duration (min)', 'Completed', 'Tag'],
      ...focusRows.map((r) => [
        DateFormat('yyyy-MM-dd HH:mm').format(r.startTime),
        r.endTime.difference(r.startTime).inMinutes,
        r.completed,
        r.tag ?? '',
      ]),
    ]);
    final focusFile = File('${dir.path}/focus_$timestamp.csv');
    await focusFile.writeAsString(focusCsv);

    // Journal
    final journalRows = await db.select(db.journalEntries).get();
    final journalCsv = const ListToCsvConverter().convert([
      ['Date', 'Mood', 'Body', 'Tags'],
      ...journalRows.map((r) => [
        DateFormat('yyyy-MM-dd HH:mm').format(r.date),
        r.moodIndex + 1,
        r.body ?? '',
        r.tags,
      ]),
    ]);
    final journalFile = File('${dir.path}/journal_$timestamp.csv');
    await journalFile.writeAsString(journalCsv);

    // Share all files
    await Share.shareXFiles(
      [
        XFile(sleepFile.path),
        XFile(stressFile.path),
        XFile(focusFile.path),
        XFile(journalFile.path),
      ],
      subject: 'Mental Clarity Data Export',
    );
  }
}