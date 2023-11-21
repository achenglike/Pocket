// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:flutter_js/quickjs/ffi.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pocket/domain/models/cloud_sync_model.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/string.dart';
import 'package:tuple/tuple.dart';
import 'package:webdav_client/webdav_client.dart';

import 'cloud/models/cloud_models.dart';

class SyncCloudService {
  final StreamController<List<MediaDesc>> _couldMedias = StreamController();

  Stream<List<MediaDesc>> get couldMedias => _couldMedias.stream;

  final String _remoteWebDAVDir = "/_pocketPrivate";

  String get _remoteWebDAVSynchronizingConfig =>
      _remoteWebDAVDir + "/synchronizing.conf";
  final String _mediaDescExt = "des";
  List<WebDAVSynchronizingState> _synchronizingMedias = [];
  final String _localCacheDir = "cache/webdav";
  final String _zipMediaExt = "sync";

  Tuple3<String, Client?, io.Directory?> _clientNow =
      const Tuple3('', null, null);

  Completer<void>? _syncCompleter;

  Future<void> _startProcessing() async {
    while (true) {
      if (_synchronizingMedias.isNotEmpty) {
        var syncNode = _synchronizingMedias.first;
        logger.d("sync media:${syncNode.toJson()}");
        if (syncNode.syncSet == 1) {
          // upload
          // zip dir to taskid.zip
          await _uploadToCloud(syncNode);

          // write cover
          // delete file
        } else if (syncNode.syncSet == 2) {
          // download
          // download taskid.zip from remote webdav
          // unzip taskid.zip to targetdir
        }
        _synchronizingMedias.remove(syncNode);
        await _writeSyncSet();
        _loadWebDAVDir();
      } else {
        _syncCompleter = Completer();
        await _syncCompleter?.future;
      }
    }
  }

  Future<void> _uploadToCloud(WebDAVSynchronizingState syncNode) async {
    var encoder = ZipFileEncoder();
    var cacheFolder = (await getTemporaryDirectory()).path;
    var fileName = "${syncNode.mediaId}.$_zipMediaExt";
    var targetFile = "$cacheFolder${Platform.pathSeparator}$fileName";
    encoder.zipDirectory(Directory(syncNode.terminalPath),
        filename: targetFile);
    // upload to cloud
    if (_clientNow.item2 != null && _clientNow.item3 != null) {
      var client = _clientNow.item2!;
      await client.writeFromFile(
          targetFile, "$_remoteWebDAVDir${Platform.pathSeparator}$fileName");
      io.File(targetFile).deleteSync();
      var mediaDesc = syncNode.mediaDesc;
      // write desc
      var descFile =
          "$_remoteWebDAVDir${Platform.pathSeparator}${mediaDesc.id}.$_mediaDescExt";
      await client.write(descFile,
          Uint8List.fromList(utf8.encode(jsonEncode(mediaDesc.toJson()))));
      // write cover
      var cover = mediaDesc.cover;
      if (cover != null) {
        var localCover = syncNode.terminalPath + Platform.pathSeparator + cover;
        await client.writeFromFile(
            localCover, "$_remoteWebDAVDir${Platform.pathSeparator}$cover");
      }
    } else {
      throw Exception("webdav client not ready");
    }
  }

  Future<void> connect(String url, String user, String password) async {
    var client = newClient(url, user: user, password: password, debug: true);
    await client.ping();
    await client.mkdir(_remoteWebDAVDir);
    var key = calculateMD5("$url$user");
    if (_clientNow.item1 != key) {
      // _couldMedias.add([]);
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
    _startProcessing();
  }

  Future<void> disconnect() async {
    _clientNow = const Tuple3('', null, null);
    _synchronizingMedias = [];
    _couldMedias.add([]);
  }

  Future<void> _loadWebDAVDir() async {
    if (_clientNow.item2 != null && _clientNow.item3 != null) {
      var client = _clientNow.item2!;
      var localCacheFolder = _clientNow.item3!;
      // read media sync data
      var webDAVFiles = await client.readDir(_remoteWebDAVDir);
      await _syncDesc2Local(webDAVFiles, localCacheFolder, client);
      _readDescList(client, localCacheFolder);
      _synchronizingMedias = await _readSyncSet(client);
      // todo check up complate media source if exist
      var medias = await _readDescList(client, localCacheFolder);
      // notify stream
      _couldMedias.add(medias);
    } else {
      _synchronizingMedias = [];
      _couldMedias.add([]);
    }
  }

  Future<void> _syncDesc2Local(List<File> webDAVFiles,
      io.Directory localCacheFolder, Client client) async {
    // remove cloud not existed old files
    for (var file in localCacheFolder.listSync()) {
      if (file is io.File) {

        if (!webDAVFiles.any((element) => element.name == uriGetFileName(file.path))) {
          logger.e("deleted file:${file.path}");
          file.deleteSync();
        }
      }
    }
    // sync desc files
    for (var webDAVFile in webDAVFiles) {
      if (isImageName(webDAVFile.name ?? "") || _isDescFile(webDAVFile.name)) {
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
    return fileName != null && fileName.endsWith(".$_mediaDescExt");
  }

  String _localWebDAVFilePath(io.Directory dir, String name) {
    return dir.path + io.Platform.pathSeparator + name;
  }

  Future<void> _writeSyncSet() async {
    // write _synchronizingMedias to local
    if (_clientNow.item2 != null && _clientNow.item3 != null) {
      var client = _clientNow.item2!;
      // convert _synchronizingMedias to json string
      client.c.options.contentType = "application/octet-stream";
      await client.write(
          _remoteWebDAVSynchronizingConfig,
          Uint8List.fromList(utf8.encode(jsonEncode(
              _synchronizingMedias.map((e) => e.toJson()).toList()))));
    } else {
      throw Exception("webdav client not ready");
    }
  }

  Future<List<WebDAVSynchronizingState>> _readSyncSet(Client client) async {
    try {
      var bytes = await client.read(_remoteWebDAVSynchronizingConfig);
      List<WebDAVSynchronizingState> list = List<WebDAVSynchronizingState>.from(
          jsonDecode(utf8.decode(bytes))
              .map((e) => WebDAVSynchronizingState.fromJson(e)));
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
    // todo check if zip file exist
    return Future.wait(descList.map((e) async {
      var value = await io.File(e.path).readAsString();
      var desc = MediaDesc.fromJson(jsonDecode(value));
      if (desc.cover?.isNotEmpty == true) {
        desc.cover =
            localCacheFolder.path + desc.cover!;
      }
      return desc;
    }));
  }

  Future<void> syncToCloud(MediaDesc mediaDesc, Directory taskDirectory) async {
    var sync =
        _synchronizingMedias.firstWhereOrNull((e) => e.mediaId == mediaDesc.id);
    if (sync == null) {
      _synchronizingMedias.add(WebDAVSynchronizingState(
          mediaDesc.id, 1, taskDirectory.path, mediaDesc));
      await _writeSyncSet();
      if (_syncCompleter != null && !_syncCompleter!.isCompleted) {
        _syncCompleter?.complete();
      }
    }
  }

  Future<void> removeCloud(SyncMedia media) async {
    // zip,cover,desc
    if (_clientNow.item2 != null && _clientNow.item3 != null) {
      var client = _clientNow.item2!;
      if (media.mediaCover?.isNotEmpty ?? false) {
        await client.remove(
            "$_remoteWebDAVDir${Platform.pathSeparator}${uriGetFileName(media.mediaCover ?? "")}");
      }
      await client.remove(
          "$_remoteWebDAVDir${Platform.pathSeparator}${media.mediaId}.$_zipMediaExt");
      await client.remove(
          "$_remoteWebDAVDir${Platform.pathSeparator}${media.mediaId}.$_mediaDescExt");
      _loadWebDAVDir();
    }
  }
}
