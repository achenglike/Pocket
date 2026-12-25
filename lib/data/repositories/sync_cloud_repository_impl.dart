// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';

import 'package:flutter_js/quickjs/ffi.dart';
import 'package:pocket/data/datasources/local/database/convert/bean_convert.dart';
import 'package:pocket/data/datasources/local/database_service.dart';
import 'package:pocket/data/datasources/local/task_service.dart';
import 'package:pocket/data/datasources/remote/cloud/models/cloud_models.dart';
import 'package:pocket/data/datasources/remote/sync_cloud_service.dart';
import 'package:pocket/domain/models/cloud_sync_model.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/domain/repositories/sync_cloud_repository.dart';
import 'package:tuple/tuple.dart';


class SyncCloudRepositoryImpl extends SyncCloudRepository {
  final SyncCloudService _syncCloudService;
  final DatabaseService _databaseService;
  final TaskService _taskService;

  List<SyncMedia> _syncMedia = [];
  final StreamController<List<SyncMedia>> _syncMediaController = StreamController();

  SyncCloudRepositoryImpl(
      this._syncCloudService, this._databaseService, this._taskService) {
    _syncCloudService.couldMedias.listen((event) async {
      // merge cloud, local and state
      var descList = event;
      _syncMedia = await _mergeLocalCloud(descList);
      _syncMediaController.add(_syncMedia);
    });

    _syncCloudService.synchronizingResultCall = (synchronizing) async {
      if (synchronizing.syncSet == webDAVSynchronizingDownload) {
        // convert json file to Task
        Task task = await _taskService.readTaskDir(synchronizing.terminalPath);
        // update Task to db
        await _databaseService.updateTask(task.toTaskBean());
      }
      // update state
      var media = _syncMedia.firstWhereOrNull((element) => element.mediaId == synchronizing.mediaId);
      switch (synchronizing.syncSet) {
        case webDAVSynchronizingDownload:
          media?.state = syncStateSync;
          break;
        case webDAVSynchronizingUpload:
          media?.state = syncStateSync;
          break;
        case webDAVSynchronizingRemoveCloud:
          media?.state = syncStateLocal;
          break;
      }
      _syncMediaController.add(_syncMedia);
    };
  }

  @override
  Future<void> connect(String url, String user, String password) {
    return _syncCloudService.connect(url, user, password);
  }

  @override
  Future<void> disconnect() {
    return _syncCloudService.disconnect();
  }

  @override
  Stream<List<SyncMedia>> syncMedias() {
    return _syncMediaController.stream;
  }

  @override
  Future<void> syncToCloud(List<SyncMedia> medias) async {
    var tasks = await _taskService.tasksByIds(medias.map((e) => e.mediaId).toList());
    var mediaTuples = tasks.map((task) {
      var cover = taskCover(task);
      if (cover != null) {
        cover = cover.substring(cover.lastIndexOf('/') + 1);
      }
      return Tuple2(MediaDesc(task.id, task.title, cover, task.createTime), _taskService.taskDirectory(task.id));
    }).toList();
    return _syncCloudService.syncToCloud(mediaTuples);
  }

  @override
  Future<void> downFromCloud(List<SyncMedia> medias) {
    var mediaTuples = medias
        .map((media) => Tuple2(
            MediaDesc(media.mediaId, media.mediaName, media.mediaCover,
                media.createTime),
            _taskService.taskDirectory(media.mediaId)))
        .toList();
    return _syncCloudService.downFromCloud(mediaTuples);
  }

  @override
  Future<void> removeCloud(SyncMedia media) {
    return _syncCloudService.removeCloud(MediaDesc(
        media.mediaId, media.mediaName, media.mediaCover, media.createTime));
  }


  @override
  Stream<List<String>> synchronizingPending() {
    return _syncCloudService.synchronizingPending;
  }

  Future<List<SyncMedia>> _mergeLocalCloud(List<MediaDesc> descList) async {
    // get data from db
    var localTaskIds =
        (await _databaseService.getFinishTaskId()).whereType<String>().toList();
    // merge cloud, local and state
    Map<String, SyncMedia> mediaMap = {};
    for (var desc in descList) {
      var id = desc.id;
      var state = localTaskIds.contains(id) ? syncStateSync : syncStateCloud;
      mediaMap[id] =
          SyncMedia(id, desc.title, desc.cover, desc.createTime, state);
    }

    // query unset task
    var queryTaskIds =
        localTaskIds.where((taskId) => !mediaMap.containsKey(taskId)).toList();
    var localTasks = await _taskService.tasksByIds(queryTaskIds);
    for (var task in localTasks) {
      mediaMap.putIfAbsent(
          task.id,
          () => SyncMedia(task.id, task.title, taskCover(task), task.createTime,
              syncStateLocal));
    }
    var merged = mediaMap.values.toList();
    merged.sort((a, b) => b.createTime.compareTo(a.createTime));
    return merged;
  }
}
