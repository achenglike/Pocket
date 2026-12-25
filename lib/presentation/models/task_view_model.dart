// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_js/quickjs/ffi.dart';
import 'package:image_size_getter/file_input.dart';
import 'package:image_size_getter/image_size_getter.dart';
import 'package:intl/intl.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/locator.dart';
import 'package:pocket/presentation/service/nsfw_service.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/string.dart';

class TaskView {
  final Task task;
  int coverWidth = 0;
  int coverHeight = 0;
  bool blur = false;

  TaskView._internal(this.task);

  String get id {
    return task.id;
  }

  String get title {
    return task.title;
  }

  String get desc {
    return task.richText ? task.content.sample() : task.content.sample();
  }

  String get createTime {
    return fmtTime(task.createTime);
  }

  String? get cover {
    return (task.cover != null && File(task.cover!.url).existsSync()
            ? task.cover
            : task.medias.firstWhereOrNull(
                (e) => e.type == ContentMainType.image && File(e.url).existsSync() && isImageName(e.url)))
        ?.url;
  }
}

Future<TaskView> _from(Task task) async {
  var result = TaskView._internal(task);
  var cover = result.cover;
  if (cover != null) {
    // read image size
    late Size size;
    try {
      size = ImageSizeGetter.getSize(FileInput(File(cover)));
    } catch (e) {
      logger.e("get file size fail", e);
      size = const Size(0, 0);
    }
    var sfw = await locator<NsfwService>().sfw(cover);
    result
      ..coverHeight = size.height
      ..coverWidth = size.width
      ..blur = !sfw;
  }
  return result;
}



Future<List<TaskView>> from(List<Task> tasks) async {
  return await Future.wait(tasks.map((i) => _from(i)));
}

extension _StringX on String {
  String sample() {
    return Bidi.stripHtmlIfNeeded(this).trimLeft();
  }
}
