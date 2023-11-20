// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:path_provider/path_provider.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/string.dart';
import 'package:tuple/tuple.dart';
import 'package:webdav_client/webdav_client.dart';

import 'cloud/models/cloud_models.dart';

class SyncCloudService {
  final StreamController<Tuple2<List<WebDAVSyncState>, List<MediaDesc>>>
      _couldMedias = StreamController();

  Stream<Tuple2<List<WebDAVSyncState>, List<MediaDesc>>> get couldMedias =>
      _couldMedias.stream;

  final String _remoteWebDAVDir = "/_pocketPrivate";

  String get _remoteWebDAVSyncConfig => _remoteWebDAVDir + "/sync.conf";
  final String _localCacheDir = "cache/webdav";

  Tuple3<String, Client?, io.Directory?> _clientNow =
      const Tuple3('', null, null);

  Future<void> connect(String url, String user, String password) async {
    var client = newClient(url, user: user, password: password, debug: true);
    await client.ping();
    await client.mkdir(_remoteWebDAVDir);
    var key = calculateMD5("$url$user");
    if (_clientNow.item1 != key) {
      _couldMedias.add(const Tuple2([], []));
      var appDir = await getApplicationSupportDirectory();
      // create local cache for webdav description files
      var localCacheFolder = io.Directory(appDir.path +
          io.Platform.pathSeparator +
          _localCacheDir +
          io.Platform.pathSeparator +
          _clientNow.item1);
      if (!localCacheFolder.existsSync()) {
        localCacheFolder.createSync(recursive: true);
      }
      _clientNow = Tuple3(key, client, localCacheFolder);
    }
    _loadWebDAVDir();
  }

  Future<void> disconnect() async {
    _clientNow = const Tuple3('', null, null);
    _couldMedias.add(const Tuple2([], []));
  }

  Future<void> _loadWebDAVDir() async {
    if (_clientNow.item2 != null && _clientNow.item3 != null) {
      var client = _clientNow.item2!;
      var localCacheFolder = _clientNow.item3!;
      // read media sync data
      var webDAVFiles = await client.readDir(_remoteWebDAVDir);
      await _syncDesc2Local(webDAVFiles, localCacheFolder, client);
      _readDescList(client, localCacheFolder);
      var syncSet = await _readSyncSet(client);
      var medias = await _readDescList(client, localCacheFolder);
      // notify stream
      _couldMedias.add(Tuple2(syncSet, medias));
    } else {
      _couldMedias.add(const Tuple2([], []));
    }
  }

  Future<void> _syncDesc2Local(List<File> webDAVFiles,
      io.Directory localCacheFolder, Client client) async {
    for (var webDAVFile in webDAVFiles) {
      if (_isCoverImg(webDAVFile.name) || _isDescFile(webDAVFile.name)) {
        var localFilePath =
            _localWebDAVFilePath(localCacheFolder, webDAVFile.name!);
        if (!io.File(localFilePath).existsSync()) {
          // download to tmp
          var tmpFile = io.File(localFilePath + ".tmp");
          await client.read2File(webDAVFile.path!, tmpFile.path);
          tmpFile.renameSync(localFilePath);
        }
      }
    }
  }

  bool _isDescFile(String? fileName) {
    return fileName != null && fileName.endsWith(".des");
  }

  bool _isCoverImg(String? fileName) {
    // todo _cover 的标识还是要有的
    return fileName != null &&
        (fileName.endsWith(".jpg") || fileName.endsWith(".png"));
  }

  String _localWebDAVFilePath(io.Directory dir, String name) {
    return dir.path + io.Platform.pathSeparator + name;
  }

  Future<List<WebDAVSyncState>> _readSyncSet(Client client) async {
    try {
      var bytes = await client.read(_remoteWebDAVSyncConfig);
      List<WebDAVSyncState> list =
      jsonDecode(utf8.decode(bytes)).map((e) => WebDAVSyncState.fromJson(e));
      return list;
    } catch (e) {
      logger.e(e);
      return [];
    }
  }

  Future<List<MediaDesc>> _readDescList(
      Client client, io.Directory localCacheFolder) async {
    var descList =
        localCacheFolder.listSync().where((e) => _isDescFile(e.path)).toList();
    return Future.wait(descList.map((e) async {
      var value = await io.File(e.path).readAsString();
      var desc = MediaDesc.fromJson(jsonDecode(value));
      if (desc.cover?.isNotEmpty == true) {
        desc.cover =
            localCacheFolder.path + io.Platform.pathSeparator + desc.cover!;
      }
      return desc;
    }));
  }
}
