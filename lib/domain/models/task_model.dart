import 'dart:convert';

import 'package:uuid/uuid.dart';

const int taskStateWaiting = 0;
const int taskStateLoading = 1;
const int taskStateFinish = 2;
const int taskStateFail = -1;

class Task {
  String id;
  String url;
  String redirectUrl;
  String title;
  String content;
  bool richText;
  String cover;
  List<String> images;
  List<String> videos;
  List<String> files;
  int createTime;
  int state;

  Task._make(this.id, this.url, this.redirectUrl, this.title, this.content, this.richText, this.cover,
      this.images, this.videos, this.files, this.createTime, this.state);

  Task.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        url = json['url'],
        redirectUrl = json['redirectUrl']?? "",
        title = json['title'] ?? "",
        content = json['content'] ?? "",
        richText = json['richText'] ?? false,
        cover = json['cover'] ?? "",
        images = jsonDecode((json['images'] as String?) ?? "[]").map<String>((e) => e.toString()).toList(),
        videos = jsonDecode((json['videos'] as String?) ?? "[]").map<String>((e) => e.toString()).toList(),
        files = jsonDecode((json['files'] as String?) ?? "[]").map<String>((e) => e.toString()).toList(),
        createTime = json['createTime'],
        state = json['state'];

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'redirectUrl': redirectUrl,
        'title': title,
        'content': content,
        'richText': richText,
        'cover': cover,
        'images': jsonEncode(images),
        'videos': jsonEncode(videos),
        'files': jsonEncode(files),
        'createTime': createTime,
        'state': state,
      };
}

Task newTask(String url, String redirectUrl, String title, String content,
    {bool richText = false,
    String cover = "",
    List<String> images = const [],
    List<String> videos = const [],
    List<String> files = const [],
    int state = taskStateWaiting}) {
  return Task._make(const Uuid().v4(), url, redirectUrl, title, content, richText, cover, images,
      videos, files, DateTime.now().millisecondsSinceEpoch, state);
}

class DownNow {
  Task task;
  int percentage;

  DownNow(this.task, this.percentage);
}

class TaskSize {
  int success;
  int pending;
  int fail;

  TaskSize(this.success, this.pending, this.fail);
}
