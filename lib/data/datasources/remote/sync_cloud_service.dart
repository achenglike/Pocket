// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pocket/utils/device.dart';
import 'package:pocket/utils/extensions/remeber_stream_controller.dart';
import 'package:pocket/utils/functions.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/string.dart';
import 'package:tuple/tuple.dart';
import 'package:webdav_client/webdav_client.dart';

import 'cloud/models/cloud_models.dart';

typedef SynchronizingResultCall = void Function(
    WebDAVSynchronizingPending synchronizing);

class SyncCloudService {
  final StreamController<List<String>> _synchronizingPending =
      StreamController();

  Stream<List<String>> get synchronizingPending => _synchronizingPending.stream;
  final RememberStreamController<List<MediaDesc>> _couldMedias = RememberStreamController();

  Stream<List<MediaDesc>> get couldMedias => _couldMedias.stream;

  final String _remoteWebDAVDir = "/_pocketPrivate";

  Future<String> _remoteWebDAVSynchronizingConfig() async {
    return _remoteWebDAVDir + "/${(await deviceId())}-synchronizing.conf";
  }

  final String _mediaDescExt = "des";
  List<WebDAVSynchronizingPending> _synchronizingMedias = [];
  SynchronizingResultCall? synchronizingResultCall;
  final String _localCacheDir = "cache/webdav";
  final String _zipMediaExt = "sync";

  Tuple3<String, Client?, io.Directory?> _clientNow =
      const Tuple3('', null, null);

  Completer<void>? _syncCompleter;

  Future<void> _startProcessing() async {
    while (true) {
      _synchronizingPending
          .add(_synchronizingMedias.map((e) => e.mediaId).toList());
      if (_synchronizingMedias.isNotEmpty) {
        var syncNode = _synchronizingMedias.first;
        logger.d("sync media:${syncNode.toJson()}");
        bool taskSuccess = false;
        try {
          await retry(() async {
            if (syncNode.syncSet == webDAVSynchronizingUpload) {
              await _uploadToCloud(syncNode);
            } else if (syncNode.syncSet == webDAVSynchronizingDownload) {
              await _downloadFromCloud(syncNode);
            } else if (syncNode.syncSet == webDAVSynchronizingRemoveCloud) {
              await _removeFromCloud(syncNode);
            }
          });
          taskSuccess = true;
        } catch (e, stack) {
          logger.e(e, "task:${syncNode.mediaDesc} error", stack);
        }
        if (taskSuccess) {
          _synchronizingMedias.remove(syncNode);
          await _writeSyncSet();
          synchronizingResultCall?.call(syncNode);
          _synchronizingPending
              .add(_synchronizingMedias.map((e) => e.mediaId).toList());
        } else {
          // take this task to end to continue next task
          logger.w("skip task:${syncNode.mediaDesc}");
          _synchronizingMedias.remove(syncNode);
          _synchronizingMedias.add(syncNode);
          _synchronizingPending
              .add(_synchronizingMedias.map((e) => e.mediaId).toList());
        }
      } else {
        _syncCompleter = Completer();
        await _syncCompleter?.future;
      }
    }
  }

  Future<void> _uploadToCloud(WebDAVSynchronizingPending syncNode) async {
    var encoder = ZipFileEncoder();
    var cacheFolder = (await getTemporaryDirectory()).path;
    var fileName = _mediaZipFileName(syncNode.mediaId);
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
      // write local cache
      try {
        var localCacheFolder = _clientNow.item3!;
        var localDescFile = io.File(_localWebDAVFilePath(localCacheFolder, "${mediaDesc.id}.$_mediaDescExt"));
        if (!localDescFile.existsSync()) {
          localDescFile.createSync(recursive: true);
          localDescFile.writeAsString(jsonEncode(mediaDesc.toJson()));
        }
        if (cover!= null) {
          var cacheCoverPath = _localWebDAVFilePath(localCacheFolder, cover);
          if (!io.File(cacheCoverPath).existsSync()) {
            var localCover = syncNode.terminalPath + Platform.pathSeparator + cover;
            await io.File(localCover).copy(cacheCoverPath);
          }
          mediaDesc.cover = cacheCoverPath;
        }
      } catch (e) {
        logger.e(e);
      }
      _couldMedias.add([mediaDesc, ...(_couldMedias.lastValue??[])]);
    } else {
      throw Exception("webdav client not ready");
    }
  }

  _mediaZipFileName(String mediaId) {
    return "$mediaId.$_zipMediaExt";
  }

  Future<void> _removeFromCloud(WebDAVSynchronizingPending syncNode) async {
    // zip,cover,desc
    if (_clientNow.item2 != null && _clientNow.item3 != null) {
      var client = _clientNow.item2!;
      var media = syncNode.mediaDesc;
      if (media.cover?.isNotEmpty ?? false) {
        await client.remove(
            "$_remoteWebDAVDir${Platform.pathSeparator}${uriGetFileName(media.cover ?? "")}");
      }
      await client.remove(
          "$_remoteWebDAVDir${Platform.pathSeparator}${media.id}.$_zipMediaExt");
      await client.remove(
          "$_remoteWebDAVDir${Platform.pathSeparator}${media.id}.$_mediaDescExt");
      // not remove local directly could remove by next connect
      _couldMedias.add((_couldMedias.lastValue ?? []).where((element) => element.id != media.id).toList());
    } else {
      throw Exception("webdav client not ready");
    }
  }

  Future<void> _downloadFromCloud(WebDAVSynchronizingPending syncNode) async {
    if (_clientNow.item2 != null && _clientNow.item3 != null) {
      var client = _clientNow.item2!;
      // down to template dir from cloud
      var cacheFolder = (await getTemporaryDirectory()).path;
      var fileName = _mediaZipFileName(syncNode.mediaId);
      var localZipFile = "$cacheFolder${Platform.pathSeparator}$fileName";
      await client.read2File(
          "$_remoteWebDAVDir${Platform.pathSeparator}$fileName", localZipFile);
      // unzip downloaded file
      var targetDir = Directory(syncNode.terminalPath);
      if (targetDir.existsSync()) {
        targetDir.deleteSync(recursive: true);
      }
      targetDir.createSync(recursive: true);

      final inputStream = InputFileStream(localZipFile);
      final archive = ZipDecoder().decodeBuffer(inputStream);
      extractArchiveToDisk(archive, targetDir.path);
      _couldMedias.add(_couldMedias.lastValue??[]);
    } else {
      throw Exception("webdav client not ready");
    }
  }

  Future<void> connect(String url, String user, String password) async {
    var client = newClient(url, user: user, password: password, debug: true);
    await client.ping();
    var key = calculateMD5("$url$user");
    if (_clientNow.item1 != key) {
      await client.mkdir(_remoteWebDAVDir);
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
      _synchronizingMedias = await _readSyncSet(client);
      var medias = await _readDescList(localCacheFolder);
      // notify stream
      _couldMedias.add(medias);
      _startProcessing();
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
        if (!webDAVFiles
            .any((element) => element.name == uriGetFileName(file.path))) {
          file.deleteSync();
        }
      }
    }
    // sync desc files
    for (var webDAVFile in webDAVFiles) {
      if (isImageName(webDAVFile.name ?? "") || _isDescFile(webDAVFile.name)) {
        if (_isDescFile(webDAVFile.name)) {
          // not exist zip file, drop it
          if (!webDAVFiles.any((file) =>
              file.name ==
              webDAVFile.name
                  ?.replaceFirst(".$_mediaDescExt", ".$_zipMediaExt"))) {}
        }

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
          await _remoteWebDAVSynchronizingConfig(),
          Uint8List.fromList(utf8.encode(jsonEncode(
              _synchronizingMedias.map((e) => e.toJson()).toList()))));
    } else {
      throw Exception("webdav client not ready");
    }
  }

  Future<List<WebDAVSynchronizingPending>> _readSyncSet(Client client) async {
    try {
      var bytes = await client.read(await _remoteWebDAVSynchronizingConfig(),);
      List<WebDAVSynchronizingPending> list =
          List<WebDAVSynchronizingPending>.from(jsonDecode(utf8.decode(bytes))
              .map((e) => WebDAVSynchronizingPending.fromJson(e)));
      return list;
    } catch (e) {
      logger.e(e);
      return [];
    }
  }

  Future<List<MediaDesc>> _readDescList(io.Directory localCacheFolder) async {
    var descList =
        localCacheFolder.listSync().where((e) => _isDescFile(e.path)).toList();
    return Future.wait(descList.map((e) async {
      var value = await io.File(e.path).readAsString();
      var desc = MediaDesc.fromJson(jsonDecode(value));
      if (desc.cover?.isNotEmpty == true) {
        desc.cover = localCacheFolder.path + desc.cover!;
      }
      return desc;
    }));
  }

  Future<void> _addSynchronizingPending(
      List<Tuple2<MediaDesc, Directory?>> mediaTuples, int operation) async {
    var synchronizingMediaIds =
        _synchronizingMedias.map((e) => e.mediaId).toList();
    var couldAppendMedias = mediaTuples.where(
        (tuple) => synchronizingMediaIds.contains(tuple.item1.id) == false);
    for (var mediaTuple in couldAppendMedias) {
      var mediaDesc = mediaTuple.item1;
      var taskDirectory = mediaTuple.item2;
      _synchronizingMedias.add(WebDAVSynchronizingPending(
          mediaDesc.id, operation, taskDirectory?.path ?? "/tmp", mediaDesc));
      _synchronizingPending
          .add(_synchronizingMedias.map((e) => e.mediaId).toList());
    }
    await _writeSyncSet();
    if (_syncCompleter != null && !_syncCompleter!.isCompleted) {
      _syncCompleter?.complete();
    }
  }

  Future<void> syncToCloud(
      List<Tuple2<MediaDesc, Directory>> mediaTuples) async {
    return _addSynchronizingPending(mediaTuples, webDAVSynchronizingUpload);
  }

  Future<void> downFromCloud(
      List<Tuple2<MediaDesc, Directory>> mediaTuples) async {
    return _addSynchronizingPending(mediaTuples, webDAVSynchronizingDownload);
  }

  Future<void> removeCloud(MediaDesc mediaDesc) async {
    return _addSynchronizingPending(
        [Tuple2(mediaDesc, null)], webDAVSynchronizingRemoveCloud);
  }
}
