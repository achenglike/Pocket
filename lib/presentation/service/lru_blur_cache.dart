// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:pocket/utils/lrucache/lru_map.dart';
import 'package:pocket/utils/nsfw/nsfw_result.dart';

class LruBlurCache {
  final LruMap<String, NsfwResult> _map = LruMap();
  late File _backup;
  final int maxCount = 400;
  Timer? _saveFileTimer;

  LruBlurCache(String backupFile) {
    _backup = File(backupFile);
    // restore from file
    _loadFile();
  }

  void _loadFile() {
    if (_backup.existsSync()) {
      var string = _backup.readAsStringSync();
      List list = jsonDecode(string);
      var beans = list
          .map((e) => _SaveBean.fromJson(e))
          .map((e) => MapEntry(e.path, NsfwResult(e.sfw, e.nsfw)));
      _map.addEntries(beans);
    }
  }

  void _saveFile() {
    var beans = _map.entries
        .map((e) => _SaveBean(e.key, e.value.sfw, e.value.nsfw).toJson())
        .toList();
    _backup.writeAsString(jsonEncode(beans));
  }

  void operator []=(String key, NsfwResult value) {
    _map.putIfAbsent(key, () => value);
    if (_saveFileTimer != null && _saveFileTimer!.isActive) {
      _saveFileTimer?.cancel();
    }
    _saveFileTimer = Timer(const Duration(seconds: 5), _saveFile);
  }

  NsfwResult? operator [](String key) {
    var result = _map[key];
    _saveFile();
    return result;
  }
}

class _SaveBean {
  String path;
  double sfw;
  double nsfw;

  _SaveBean(this.path, this.sfw, this.nsfw);

  _SaveBean.fromJson(Map<String, dynamic> json)
      : path = json['path'],
        sfw = json['sfw'],
        nsfw = json['nsfw'];

  Map<String, dynamic> toJson() => {
        'path': path,
        'sfw': sfw,
        'nsfw': nsfw,
      };
}
