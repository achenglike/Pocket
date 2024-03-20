// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/extensions/github_proxy_extensions.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/net/net_client.dart';

class SpiderResource {
  final StreamController<List<SpiderScript>> _localSpiders =
      StreamController.broadcast();

  final StreamController<SpiderInitResult> _spiderInitial =
      StreamController.broadcast();

  final String _spiderConfigExt = "spider.node.json";
  final String _spiderFolder = "parseScript";
  final _dio = Dio()..interceptors.add(LogInterceptor());

  factory SpiderResource() => _instance;

  static late final SpiderResource _instance = SpiderResource._internal();

  SpiderResource._internal() {
    getLocalSpiderScript().then((locals) async {
      _localSpiders.add(locals);
      if (locals.isEmpty) {
        _spiderInitial.add(SpiderInitResult.initializing());
      }
      try {
        final remotes = await getNetSpiderScript();
        final localDate = locals.fold<Map<String, String>>({}, (map, e) {
          map[e.id] = e.updateTime;
          return map;
        });
        // compare and update
        await Future.forEach<SpiderScript>(remotes, (element) async {
          if (localDate.containsKey(element.id)) {
            if (localDate[element.id] != element.updateTime) {
              await saveSpiderScript(element);
            }
          } else {
            await saveSpiderScript(element);
          }
        });
        _spiderInitial.add(SpiderInitResult.success());
      } catch(e) {
        logger.e(e);
        _spiderInitial.add(SpiderInitResult.fail(e));
      }
    });
  }

  StreamController<List<SpiderScript>> localSpidersStream() {
    return _localSpiders;
  }

  Future<Directory> _parseScriptFolder() async {
    var directory = await getApplicationSupportDirectory();
    var scriptFolder = Directory(directory.path + "/$_spiderFolder");
    await scriptFolder.create(recursive: true);
    return scriptFolder;
  }

  // sync save spider script to local
  Future<void> saveSpiderScript(SpiderScript script) async {
    var scriptFolder = await _parseScriptFolder();
    var jsonFile =
        File(scriptFolder.path + '/${_fmtScriptNodeName(script.id)}');
    await jsonFile.writeAsString(script.toJson());
    // sync save script assets net resource to local
    var response = await _dio.get<List<int>>(await script.parseAsset.proxy(),
        options: Options(responseType: ResponseType.bytes));
    if (response.statusCode == HttpStatus.ok) {
      var file = File(scriptFolder.path + '/' + _fmtScriptName(script.id));
      await file.writeAsBytes(response.data!);
      _localSpiders.add(await getLocalSpiderScript());
    } else {
      await jsonFile.delete();
      throw Exception("get spider script asset error");
    }
  }

  // sync delete spider script
  Future<void> deleteSpiderScript(SpiderScript script) async {
    var scriptFolder = await _parseScriptFolder();
    var file = File(scriptFolder.path + '/${_fmtScriptNodeName(script.id)}');
    await file.delete();
    file = File(scriptFolder.path + '/' + _fmtScriptName(script.id));
    await file.delete();
    _localSpiders.add(await getLocalSpiderScript());
  }

  Future<List<SpiderScript>> getNetSpiderScript() async {
    return NetClient().get(appConfig, (data) {
      var json = jsonDecode(data);
      List extensions = json['extensions'];
      return extensions.map((element) => SpiderScript.fromJson(jsonEncode(element))).toList();
    });
  }

  String _fmtScriptName(String id) {
    return "${id}_spider.js";
  }

  String _fmtScriptNodeName(String id) {
    return "$id.$_spiderConfigExt";
  }

  Future<List<SpiderScript>> getLocalSpiderScript() async {
    var scriptFolder = await _parseScriptFolder();
    var files = scriptFolder
        .listSync()
        .where((element) => element.path.endsWith(_spiderConfigExt));
    // convert json files to SpiderScript
    var scripts = <SpiderScript>[];
    await Future.forEach<FileSystemEntity>(files, (file) async {
      var content = await File(file.path).readAsString();
      var script = SpiderScript.fromJson(content);
      var jsPath = scriptFolder.path + '/' + _fmtScriptName(script.id);
      if (File(jsPath).existsSync()) {
        script.localPath = jsPath;
        scripts.add(script);
      }
    });
    return scripts;
  }
}

enum SpiderInitStatus {
  initializing,
  success,
  error,
}

class SpiderInitResult {
  final SpiderInitStatus status;
  final Object? error;

  const SpiderInitResult._(this.status, {this.error});

  static SpiderInitResult initializing() {
    return const SpiderInitResult._(SpiderInitStatus.initializing);
  }

  static SpiderInitResult success() {
    return const SpiderInitResult._(SpiderInitStatus.success);
  }

  static SpiderInitResult fail(Object error) {
    return SpiderInitResult._(SpiderInitStatus.error, error: error);
  }
}