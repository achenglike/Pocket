import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

const int taskStateWaiting = 0;
const int taskStateLoading = 1;
const int taskStateFinish = 2;
const int taskStateFail = -1;

class Media with EquatableMixin{
  String url;
  Map<String, String> headers;

  Media(this.url, {this.headers = const {}});

  Media.fromJson(Map<String, dynamic> json)
      : url = json['url'],
        headers = json['headers'] is Map ? Map<String, String>.from(json['headers']) : const {};

  Map<String, dynamic> toJson() => {
        'url': url,
        'headers': headers,
      };

  @override
  List<Object?> get props => [url, headers];
}

class Task with EquatableMixin {
  String id;
  String url;
  String redirectUrl;
  String title;
  String content;
  bool richText;
  Media? cover;
  List<Media> images;
  List<Media> videos;
  List<Media> files;
  int createTime;
  int state;

  Task._make(
      this.id,
      this.url,
      this.redirectUrl,
      this.title,
      this.content,
      this.richText,
      this.cover,
      this.images,
      this.videos,
      this.files,
      this.createTime,
      this.state);

  Task.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        url = json['url'],
        redirectUrl = json['redirectUrl']?? "",
        title = json['title'] ?? "",
        content = json['content'] ?? "",
        richText = json['richText'] ?? false,
        cover = json['cover'] is Map ? Media.fromJson(json['cover']) : null,
        images = List<Media>.from(
            (json['images'] as List? ?? []).map((e) => Media.fromJson(e))),
        videos = List<Media>.from(
            (json['videos'] as List? ?? []).map((e) => Media.fromJson(e))),
        files = List<Media>.from(
            (json['files'] as List? ?? []).map((e) => Media.fromJson(e))),
        createTime = json['createTime'],
        state = json['state'];

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'redirectUrl': redirectUrl,
        'title': title,
        'content': content,
        'richText': richText,
        'cover': cover?.toJson(),
        'images': images.map((e) => e.toJson()).toList(),
        'videos': videos.map((e) => e.toJson()).toList(),
        'files': files.map((e) => e.toJson()).toList(),
        'createTime': createTime,
        'state': state,
      };

  @override
  List<Object?> get props => [
        id,
        url,
        redirectUrl,
        title,
        content,
        richText,
        cover,
        images,
        videos,
        files,
        createTime,
        state
      ];
}

Task newTask(String url, String redirectUrl, String title, String content,
    {bool richText = false,
    Media? cover,
    List<Media> images = const [],
    List<Media> videos = const [],
    List<Media> files = const [],
    int state = taskStateWaiting}) {
  return Task._make(
      const Uuid().v4(),
      url,
      redirectUrl,
      title,
      content,
      richText,
      cover,
      images,
      videos,
      files,
      DateTime.now().millisecondsSinceEpoch,
      state);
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
