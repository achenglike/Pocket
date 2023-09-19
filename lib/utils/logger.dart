import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';

const String _logFolder = "log";
const String _logName = "logger.log";

Future<Directory> _logDir() async {
  final dir = await getApplicationSupportDirectory();
  var logFolder = Directory(dir.path + Platform.pathSeparator + _logFolder);
  await logFolder.create(recursive: true);
  return logFolder;
}

Future<File> _logFile() async {
  var logFolder = await _logDir();
  return File(logFolder.path + Platform.pathSeparator + _logName);
}

class _FileOutput extends LogOutput {
  late File _file;
  IOSink? _sink;

  String get _dateLog => "logger_${DateTime.now().toUtc().toString()}.log";

  @override
  void init() async {
    var logFile = await _logFile();
    if (logFile.existsSync() && logFile.lengthSync() > 512 * 1024) {
      logFile.renameSync(
          (await _logDir()).path + Platform.pathSeparator + _dateLog);
      _file = await _logFile();
    } else {
      _file = logFile;
    }
    _sink = _file.openWrite(
      mode: FileMode.writeOnlyAppend,
    );
    _limitSize();
  }

  void _limitSize() {
    Future.delayed(const Duration(minutes: 3), () async {
      final logFiles = (await _logDir()).listSync();
      if (logFiles.length > 5) {
        logFiles.sort(
            (a, b) => a.statSync().modified.compareTo(b.statSync().modified));
        while (logFiles.length > 5) {
          final oldestFile = logFiles.removeAt(0);
          oldestFile.deleteSync();
        }
      }
    });
  }

  @override
  void output(OutputEvent event) {
    _sink?.writeAll(event.lines, '\n');
    _sink?.writeln();
  }

  @override
  void destroy() async {
    await _sink?.flush();
    await _sink?.close();
  }
}

Future<File> logFile() => _logFile();

var logger = kDebugMode
    ? Logger(printer: SimplePrinter())
    : Logger(
        filter: ProductionFilter(),
        printer: SimplePrinter(),
        output: _FileOutput(),
        level: Level.error);
