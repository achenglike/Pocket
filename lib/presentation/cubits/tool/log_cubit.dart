// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/utils/logger.dart';

part 'log_state.dart';

class LogCubit extends Cubit<LogState> {
  LogCubit() : super(LogInitial()) {
    logFile().then((file) {
      final fileWatcher = file.watch();
      fileWatcher.listen((event) {
        _emitLog(file);
      });
      _emitLog(file);
    });
  }

  void _emitLog(File file) {
    file.readAsLines().then((lines) {
      emit(LogValue(lines.reversed.toList()));
    });
  }
}
