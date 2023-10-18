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

class SpiderResource {
  final StreamController<List<SpiderScript>> _localSpiders =
      StreamController.broadcast();
  final String _spiderConfigExt = "spider.node.json";
  final String _spiderFolder = "parseScript";
  final String _prefUrlKey = "spider_source_url";
  final _dio = Dio()..interceptors.add(LogInterceptor());

  factory SpiderResource() => _instance;

  static late final SpiderResource _instance = SpiderResource._internal();

  SpiderResource._internal() {
    getLocalSpiderScript().then((value) {
      _localSpiders.add(value);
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
    var response = await _dio.get<String>(
        (await getSpiderSource().then((value) => value.proxy())),
        options: Options(
            responseType: ResponseType.plain,
            sendTimeout: 10000,
            receiveTimeout: 10000));
    if (response.statusCode == HttpStatus.ok) {
      var json = jsonDecode(response.data!);
      var extensions = json['extensions'];
      var scripts = <SpiderScript>[];
      await Future.forEach<dynamic>(extensions, (element) async {
        var script = SpiderScript.fromJson(jsonEncode(element));
        scripts.add(script);
      });
      return scripts;
    } else {
      throw Exception("get spider script error");
    }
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

  Future<void> updateSpiderSource(String url) async {
    await GetStorage().write(_prefUrlKey, url);
    return;
  }

  Future<String> getSpiderSource() async {
    var url = await GetStorage().read(_prefUrlKey);
    if (url == null || url.isEmpty) {
      url = appConfig;
    }
    return url;
  }
}
