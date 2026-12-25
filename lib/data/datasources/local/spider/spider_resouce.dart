// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show ByteData;

import 'package:flutter/services.dart' show rootBundle;
import 'package:archive/archive_io.dart';
import 'package:dio/dio.dart';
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
      _spiderInitial.add(SpiderInitResult.initializing());
      if (locals.isEmpty) {
        // first init, use local assets
        await _initLocalSpiders();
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
        if (locals.isEmpty) {
          // only no local spider node found
          _spiderInitial.add(SpiderInitResult.fail(e));
        } else {
          _spiderInitial.add(SpiderInitResult.success());
        }
      }
    });
  }

  StreamController<List<SpiderScript>> localSpidersStream() {
    return _localSpiders;
  }

  Stream<SpiderInitResult> spiderInitStream() {
    return _spiderInitial.stream;
  }

  Future<Directory> _parseScriptFolder() async {
    var directory = await getApplicationSupportDirectory();
    var scriptFolder = Directory(directory.path + "/$_spiderFolder");
    await scriptFolder.create(recursive: true);
    return scriptFolder;
  }

  Future<String?> _extractInitSpiderToTemporaryDirectory() async {
    // 获取临时目录路径
    Directory tempDir = await getTemporaryDirectory();
    String tempPath = tempDir.path;
    // 读取assets中的zip文件为字节流
    ByteData data = await rootBundle.load('assets/initial/spiders.zip');
    List<int> bytes = data.buffer.asUint8List();

    // 创建临时文件并写入字节流
    File zipFile = File('$tempPath/spiders.zip');
    await zipFile.writeAsBytes(bytes);
    // 目标目录路径
    String targetDirPath = '$tempPath/spiders';

    try {
      final inputStream = InputFileStream(zipFile.path);
      final archive = ZipDecoder().decodeBuffer(inputStream);
      extractArchiveToDisk(archive, targetDirPath);
      return targetDirPath;
    } catch (e) {
      return null;
    }
  }

  // sync save spider script to local
  Future<void> _saveInitSpiderScript(SpiderScript script, String sourceFolder) async {
    var scriptFolder = await _parseScriptFolder();
    var jsonFile =
    File(scriptFolder.path + '/${_fmtScriptNodeName(script.id)}');
    await jsonFile.writeAsString(script.toJson());

    // copy script.parseAsset file from sourceFolder to scriptFolder

    // script.parseAsset 是一个路径资源地址字符串，取最后的文件名
    var parseAsset = script.parseAsset.split('/').last;
    var parseAssetFile = File(sourceFolder + '/' + parseAsset);
    var file = File(scriptFolder.path + '/' + _fmtScriptName(script.id));
    await parseAssetFile.copy(file.path);
  }

  // use assets scripts to save to local
  Future<void> _initLocalSpiders() async {
    // unzip assets/initial/spiders.zip to tmp dir
    String? localFolder = await _extractInitSpiderToTemporaryDirectory();
    if (localFolder != null) {
      // read config.json in directory _localSpiders
      var files = await Directory(localFolder).list().toList();
      var jonsFile = files.firstWhere((element) => element.path.endsWith("config.json"));
      if (jonsFile is File) {
        var json = await jonsFile.readAsString();
        var initScripts = _json2Spiders(json);
        await Future.forEach<SpiderScript>(initScripts, (element) async {
          await _saveInitSpiderScript(element, localFolder);
        });
        _localSpiders.add(await getLocalSpiderScript());
      }
    }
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
      return _json2Spiders(data);
    });
  }

  List<SpiderScript> _json2Spiders(data) {
    var json = jsonDecode(data);
    List extensions = json['extensions'];
    return extensions.map((element) => SpiderScript.fromJson(jsonEncode(element))).toList();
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
