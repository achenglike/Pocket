// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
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
    ? Logger(printer: PrettyPrinter(methodCount: 6))
    : Logger(
        filter: ProductionFilter(),
        printer: _SimpleLogPrinter(),
        output: _FileOutput(),
        level: Level.warning);


class _SimpleLogPrinter extends LogPrinter {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
  static final _levelPrefixes = {
    Level.verbose: '[V]',
    Level.debug: '[D]',
    Level.info: '[I]',
    Level.warning: '[W]',
    Level.error: '[E]',
    Level.wtf: '[WTF]',
  };
  @override
  List<String> log(LogEvent event) {
    var messageStr = _stringifyMessage(event.message);
    var errorStr = event.error != null ? '  ERROR: ${event.error}' : '';
    var timeStr = 'TIME: ${_dateFormat.format(event.time)}';
    return ['${_levelPrefixes[event.level]} $timeStr $messageStr$errorStr'];
  }

  String _stringifyMessage(dynamic message) {
    final finalMessage = message is Function ? message() : message;
    if (finalMessage is Map || finalMessage is Iterable) {
      var encoder = const JsonEncoder.withIndent(null);
      return encoder.convert(finalMessage);
    } else {
      return finalMessage.toString();
    }
  }
}