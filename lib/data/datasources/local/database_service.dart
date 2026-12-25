// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pocket/data/datasources/local/database/beans.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/jieba/analysis/jieba_segmenter.dart';
import 'package:pocket/utils/logger.dart';
import 'package:remove_emoji/remove_emoji.dart';

class DatabaseService {
  final Isar _isar;
  late Stream<List<TagBean>> _tagStream;

  DatabaseService(this._isar) {
    _tagStream = _isar.tagBeans.where().watch(fireImmediately: true);
  }

  Stream<List<TagBean>> allTag() {
    return _tagStream;
  }

  Future<void> putTag(TagBean tagBean) {
    return _isar.tagBeans.put(tagBean);
  }

  Future<void> deleteTag(TagBean tagBean) {
    return _isar.tagBeans.delete(tagBean.isarId);
  }

  Stream<TaskSize> taskSize() {
    return _isar.taskBeans.watchLazy().asyncMap((event) async {
      var finish =
          await _isar.taskBeans.filter().stateEqualTo(taskStateFinish).count();
      var pending = await _isar.taskBeans
          .filter()
          .stateBetween(taskStateWaiting, taskStateLoading)
          .count();
      var fail =
          await _isar.taskBeans.filter().stateEqualTo(taskStateFail).count();
      return TaskSize(finish, pending, fail);
    });
  }

  Stream<List<TaskBean>> failTaskStream() {
    return _isar.taskBeans
        .where()
        .filter()
        .stateEqualTo(taskStateFail)
        .watch(fireImmediately: true);
  }

  Stream<List<TaskBean>> pendingTaskStream() {
    return _isar.taskBeans
        .where()
        .filter()
        .stateBetween(taskStateWaiting, taskStateLoading)
        .watch(fireImmediately: true);
  }

  Future<void> updateTask(TaskBean taskBean) async {
    final saved = await _isar.taskBeans
        .where()
        .filter()
        .persistenceIdEqualTo(taskBean.persistenceId)
        .findFirst();
    if (saved != null) {
      saved.state = taskBean.state;
      await _isar.writeTxn(() async {
        await _isar.taskBeans.put(saved);
      });
    } else {
      var remove = RemoveEmoji();
      var segmentValue = remove.clean("${taskBean.title} ${Bidi.stripHtmlIfNeeded(taskBean.content ?? "").trim()}",'', false);
      if (segmentValue.length > 200) {
        segmentValue = segmentValue.substring(0, 200);
      }
      taskBean.contentWords = await _segmentIsolate(segmentValue);
      await _isar.writeTxn(() async {
        await _isar.taskBeans.put(taskBean);
      });
    }
    return;
  }

  Future<bool> taskDelete(TaskBean taskBean) async {
    return await _isar.writeTxn(() async {
      return await _isar.taskBeans.delete(taskBean.isarId);
    });
  }

  Future<bool> taskDeleteById(String taskId) async {
    if (taskId.isEmpty) {
      return false;
    }
    return await _isar.writeTxn(() async {
      return await _isar.taskBeans.filter().persistenceIdEqualTo(taskId).deleteAll() > 0;
    });
  }

  Future<void> taskUpdateTags(TaskBean taskBean, List<TagBean> list) async {
    final saved = await _isar.taskBeans
        .where()
        .filter()
        .persistenceIdEqualTo(taskBean.persistenceId)
        .findFirst();
    if (saved != null) {
      var oldTags = saved.tags;
      var removeTags = [];
      for (var tag in oldTags) {
        if (!list.contains(tag)) {
          removeTags.add(tag);
        }
      }

      await _isar.writeTxn(() async {
        await _isar.tagBeans.putAll(list);
        for (var tag in removeTags) {
          saved.tags.remove(tag);
        }
        saved.tags.addAll(list);
        await saved.tags.save();
      });
    } else {
      // should not reach here
      taskBean.contentWords =
          await _segmentIsolate("${taskBean.title} ${taskBean.content}");
      await _isar.writeTxn(() async {
        await _isar.taskBeans.put(taskBean);
        await _isar.tagBeans.putAll(list);
        taskBean.tags.addAll(list);
        await taskBean.tags.save();
      });
    }
    return;
  }

  Future<List<TaskBean>> taskByTag(int page, int count, Tag? tag) {
    return _isar.taskBeans
        .where()
        .filter()
        .tags((q) => tag == null ? q.nameIsNull() : q.nameEqualTo(tag.name))
        .offset(page * count)
        .limit(count)
        .findAll();
  }

  Future<List<TaskBean>> tasks(String? taskId, int count, int state) async {
    if (taskId != null) {
      final anchor = await _isar.taskBeans
          .where()
          .filter()
          .persistenceIdEqualTo(taskId)
          .findFirst();
      if (anchor == null || anchor.dueDate == null) {
        throw Exception("task not found");
      }
      return _isar.taskBeans
          .filter()
          .stateEqualTo(state)
          .dueDateLessThan(anchor.dueDate)
          .sortByDueDateDesc()
          .limit(count)
          .findAll();
    } else {
      return _isar.taskBeans
          .filter()
          .stateEqualTo(state)
          .sortByDueDateDesc()
          .limit(count)
          .findAll();
    }
  }

  Future<List<TaskBean>> getUnFinishTask() {
    return _isar.taskBeans
        .filter()
        .stateEqualTo(taskStateWaiting)
        .or()
        .stateEqualTo(taskStateLoading)
        .or()
        .stateEqualTo(taskStateFail)
        .findAll();
  }

  Future<List<String?>> getFinishTaskId() {
    return _isar.taskBeans
        .filter()
        .stateEqualTo(taskStateFinish)
        .persistenceIdProperty()
        .findAll();
  }

  Future<List<TaskBean>> searchTask(int page, int count, String word) {
    return _isar.taskBeans
        .where()
        .contentWordsElementEqualTo(word)
        .offset(page * count)
        .limit(count)
        .findAll();
  }

  Future<List<TagBean>> taskTags(TaskBean taskBean) {
    return _isar.tagBeans
        .where()
        .filter()
        .tasks((q) => q.isarIdEqualTo(taskBean.isarId))
        .findAll();
  }

  Future<List<String>> _segmentIsolate(String content) async {
    final resultPort = ReceivePort();
    String dictValue = await rootBundle.loadString("assets/jieba/dict.txt");
    String probEmitValue = await rootBundle.loadString("assets/jieba/prob_emit.txt");
    await Isolate.spawn(_segment, [resultPort.sendPort, content, dictValue, probEmitValue]);
    var result = await resultPort.first as List<String>;
    return result;
  }

  static Future<Isar> initDatabase() async {
    final dir = await getApplicationSupportDirectory();
    var dbFolder = Directory(dir.path + "/isar_db");
    await dbFolder.create(recursive: true);
    return await Isar.open(
      [TaskBeanSchema, TagBeanSchema],
      directory: dbFolder.path,
    );
  }
}

Future<void> _segment(List<dynamic> args) async {
  SendPort resultPort = args[0];
  String text = args[1];
  String dictValue = args[2];
  String probEmitValue = args[3];
  // 初始化和执行分词操作
  await JiebaSegmenter.init(dictValue,probEmitValue);
  var jiebaSegmenter = JiebaSegmenter();
  var chinese = jiebaSegmenter
      .process(text, SegMode.SEARCH)
      .map((e) => e.word)
      .toList();
  var result = Isar.splitWords(_filterChineseCharacters(text))..addAll(chinese);
  Isolate.exit(resultPort, result);
}

String _filterChineseCharacters(String input) {
  final pattern = RegExp(r'[\u4e00-\u9fa5]');
  return input.replaceAll(pattern, '');
}
