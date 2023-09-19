import 'dart:io';

import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';

import 'task_down_progress.dart';
import 'media_download_strategy.dart';

Future<bool> download(
    Task task, Directory taskFolder, DownProgress progress) async {
  logger.i("start download task: ${task.toJson().toString()}");
  if (task.medias.isEmpty && task.cover == null) {
    return true;
  }

  var pageUrl = task.redirectUrl.isNotEmpty ? task.redirectUrl : task.url;

  var progressCalculate = ProgressCalculate(task, progress);
  if (task.cover != null) {
    try {
      await _executeMediaDownload(task.cover!, taskFolder.path, pageUrl, (count, total) {
      });
      progressCalculate.coverFinish();
    } catch (e) {
      logger.e("download cover error: $e");
    }
  }

  await Future.forEach<Media>(task.medias, (media) async {
    await _executeMediaDownload(media, taskFolder.path, pageUrl, (count, total) {
      progressCalculate.singleFileProgress(count, total);
    });
    progressCalculate.mediaFinish();
  });
  return true;
}

Future<bool> _executeMediaDownload(Media media, String folder, String referer, DownProgress progress) async {
  return (await getMediaDownloadStrategy(media, referer)).mediaDownload(media, folder, referer, progress);
}

