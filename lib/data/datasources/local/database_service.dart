import 'dart:async';
import 'dart:io';

import 'package:isar/isar.dart';
import 'package:jieba_flutter/analysis/jieba_segmenter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pocket/data/datasources/local/database/beans.dart';
import 'package:pocket/domain/models/tag_model.dart';

class DatabaseService {
  final Isar _isar;
  late Stream<List<TagBean>> _tagStream;
  final Completer<void> _segmentCompletion = Completer<void>();
  late JiebaSegmenter _jiebaSegmenter;

  DatabaseService(this._isar) {
    _tagStream = _isar.tagBeans.where().watch(fireImmediately: true);
    JiebaSegmenter.init().then((value) {
      _jiebaSegmenter = JiebaSegmenter();
      _segmentCompletion.complete();
    });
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

  Future<void> addTask(TaskBean taskBean) async {
    taskBean.contentWords =
        await _segment("${taskBean.title} ${taskBean.content}");
    await _isar.writeTxn(() async {
      await _isar.taskBeans.put(taskBean);
    });
    return;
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
          await _segment("${taskBean.title} ${taskBean.content}");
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

  Future<List<TaskBean>> tasks(int page, int count) {
    return _isar.taskBeans
        .where()
        .sortByDueDateDesc()
        .offset(page * count)
        .limit(count)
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

  String _filterChineseCharacters(String input) {
    final pattern = RegExp(r'[\u4e00-\u9fa5]');
    return input.replaceAll(pattern, '');
  }

  Future<List<String>> _segment(String text) async {
    await _segmentCompletion.future;
    var chinese = _jiebaSegmenter
        .process(text, SegMode.SEARCH)
        .map((e) => e.word)
        .toList();
    return Isar.splitWords(_filterChineseCharacters(text))..addAll(chinese);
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
