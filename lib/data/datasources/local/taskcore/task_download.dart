// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';

import 'task_down_progress.dart';
import 'media_download_strategy.dart';

class TaskCancelToken extends CancelToken {
  final Task task;

  TaskCancelToken(this.task):super();
}

Future<bool> download(
    Task task, Directory taskFolder, DownProgress progress, TaskCancelToken taskCancelToken) async {
  logger.i("start download task: ${task.toJson().toString()}");
  if (task.medias.isEmpty && task.cover == null) {
    return true;
  }

  var pageUrl = task.redirectUrl.isNotEmpty ? task.redirectUrl : task.url;

  var progressCalculate = ProgressCalculate(task, progress);
  if (task.cover != null) {
    try {
      await _executeMediaDownload(task.cover!, taskFolder.path, pageUrl, (count, total) {
      }, taskCancelToken);
      progressCalculate.coverFinish();
    } catch (e) {
      logger.e("download cover error: $e");
    }
  }

  await Future.forEach<Media>(task.medias, (media) async {
    await _executeMediaDownload(media, taskFolder.path, pageUrl, (count, total) {
      progressCalculate.singleFileProgress(count, total);
    }, taskCancelToken);
    progressCalculate.mediaFinish();
  });
  return true;
}

Future<bool> _executeMediaDownload(Media media, String folder, String referer, DownProgress progress, TaskCancelToken taskCancelToken) async {
  return (await getMediaDownloadStrategy(media, referer)).mediaDownload(media, folder, referer, progress, taskCancelToken);
}

