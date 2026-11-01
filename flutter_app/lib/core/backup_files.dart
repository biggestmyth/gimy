import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

class BackupFileService {
  const BackupFileService();

  static const _channel = MethodChannel('gimy/system');

  Future<bool> saveJson({
    required String fileName,
    required String contents,
  }) async =>
      await _channel.invokeMethod<bool>('saveTextFile', {
        'fileName': fileName,
        'mimeType': 'application/json',
        'contents': contents,
      }) ??
      false;

  Future<bool> saveCsv({
    required String fileName,
    required String contents,
  }) async =>
      await _channel.invokeMethod<bool>('saveTextFile', {
        'fileName': fileName,
        'mimeType': 'text/csv',
        'contents': contents,
      }) ??
      false;

  Future<String?> pickData() => _channel.invokeMethod<String>('pickDataFile');

  Future<String> appVersion() async =>
      await _channel.invokeMethod<String>('getAppVersion') ?? 'unknown';

  Future<String> writeSafetyBackup(String contents) async {
    final databaseDirectory = Directory(await getDatabasesPath());
    final backupDirectory = Directory(
      '${databaseDirectory.parent.path}/backups',
    );
    await backupDirectory.create(recursive: true);
    final stamp = DateTime.now()
        .toUtc()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final file = File('${backupDirectory.path}/gimy-before-import-$stamp.json');
    await file.writeAsString(contents, flush: true);
    return file.path;
  }
}
