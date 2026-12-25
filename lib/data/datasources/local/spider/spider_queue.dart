// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:pocket/utils/logger.dart';
import 'package:tuple/tuple.dart';

typedef TaskHandler = Future<bool> Function(String);

const String _localTaskKey = "localTask";

class SpiderQueue {
  final StreamController<Tuple2<List<String>, List<String>>> _pendingUrlStream =
      StreamController();

  Queue<String> tasks = Queue();
  Queue<String> failTask = Queue();
  final box = GetStorage();
  Completer<void>? _taskCompletion;
  final TaskHandler _taskHandler;

  SpiderQueue(this._taskHandler) {
    _load();
    _startProcessing();
  }

  void put(String url) {
    tasks.add(url);
    _sync();
    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
  }

  void remove(String url) {
    tasks.remove(url);
    failTask.remove(url);
    _sync();
  }

  void retry(String url) {
    failTask.remove(url);
    tasks.add(url);
    _sync();
    if (_taskCompletion != null && !_taskCompletion!.isCompleted) {
      _taskCompletion?.complete();
    }
  }

  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return _pendingUrlStream;
  }

  Future<void> _startProcessing() async {
    while (true) {
      if (tasks.isNotEmpty) {
        String url = tasks.first;
        bool success = await _taskHandler(url);
        if (!success) {
          logger.i("failed url:$url add to fail task");
          failTask.add(url);
        }
        tasks.remove(url);
        _sync();
      } else {
        _taskCompletion = Completer();
        await _taskCompletion?.future;
      }
    }
  }

  void _sync() {
    _pendingUrlStream.add(Tuple2(tasks.toList(), failTask.toList()));
    List<String> backup = tasks.toList();
    backup.addAll(failTask.toList());
    box.write(_localTaskKey, json.encode(backup));
  }

  _load() {
    String? local = box.read(_localTaskKey);
    if (local != null) {
      List<String> urls = List<String>.from(json.decode(local));
      tasks.addAll(urls);
      _pendingUrlStream.add(Tuple2(urls, []));
    }
  }
}
