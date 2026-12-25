// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_js/quickjs/ffi.dart';
import 'package:pocket/utils/html.dart';
import 'package:pocket/utils/string.dart';
import 'package:uuid/uuid.dart';

const int taskStateWaiting = 0;
const int taskStateLoading = 1;
const int taskStateFinish = 2;
const int taskStateFail = -1;

enum ContentMainType {
  text,
  image,
  application,
  video,
  audio,
  unkonwn
}

extension ContentMainTypeExtension on ContentMainType {
  String get value {
    switch (this) {
      case ContentMainType.text:
        return "text";
      case ContentMainType.image:
        return "image";
      case ContentMainType.application:
        return "application";
      case ContentMainType.video:
        return "video";
      case ContentMainType.audio:
        return "audio";
      case ContentMainType.unkonwn:
        return "unkonwn";
    }
  }

  static ContentMainType fromString(String string) {
    switch (string) {
      case "text":
        return ContentMainType.text;
      case "image":
        return ContentMainType.image;
      case "application":
        return ContentMainType.application;
      case "video":
        return ContentMainType.video;
      case "audio":
        return ContentMainType.audio;
      default:
        return ContentMainType.unkonwn;
    }
  }

  UrlMediaType convertUrlType() {
    if (this == ContentMainType.image) {
      return UrlMediaType.image;
    } else if (this == ContentMainType.video) {
      return UrlMediaType.video;
    } else {
      return UrlMediaType.other;
    }
  }
}

enum VideoType {
  single,
  hls,
  videoAudio // video and audio in diff url
}

extension VideoTypeExtension on VideoType {
  String get value {
    switch (this) {
      case VideoType.single:
        return "single";
      case VideoType.hls:
        return "hls";
      case VideoType.videoAudio:
        return "videoAudio";
    }
  }

  static VideoType fromString(String string) {
    switch (string) {
      case "single":
        return VideoType.single;
      case "hls":
        return VideoType.hls;
      case "videoAudio":
        return VideoType.videoAudio;
      default:
        return VideoType.single;
    }
  }
}

const String _extVideoTypeKey = "videoType";

extension VideoTypeCheckExtension on Media {
  VideoType? get checkVideoType {
    if (contentMainType == ContentMainType.video.value) {
      return VideoTypeExtension.fromString(ext[_extVideoTypeKey] ?? "");
    } else {
      return null;
    }
  }
}

class Media with EquatableMixin {
  String url;
  String contentMainType;
  Map<String, String> headers;
  Map<String, String> ext;

  Media(this.url, this.contentMainType,
      {this.headers = const {}, this.ext = const {}});

  Media.fromJson(Map<String, dynamic> json)
      : url = json['url'],
        contentMainType =
            json['contentMainType'] ?? ContentMainType.image.value,
        headers = json['headers'] is Map
            ? Map<String, String>.from(json['headers'])
            : const {},
        ext = json['ext'] is Map
            ? Map<String, String>.from(json['ext'])
            : const {};

  Map<String, dynamic> toJson() => {
        'url': url,
        'contentMainType': contentMainType,
        'headers': headers,
        'ext': ext,
      };

  @override
  List<Object?> get props => [url, headers];
}

extension MediaType on Media {
  ContentMainType get type => ContentMainTypeExtension.fromString(contentMainType);
}

class Task with EquatableMixin {
  String id;
  String url;
  String redirectUrl;
  String title;
  String content;
  bool richText;
  Media? cover;
  List<Media> medias;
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
      this.medias,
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
        medias = List<Media>.from(
            (json['medias'] as List? ?? []).map((e) => Media.fromJson(e))),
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
        'medias': medias.map((e) => e.toJson()).toList(),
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
        medias,
        createTime,
        state
      ];
}

Task newTask(String url, String redirectUrl, String title, String content,
    {bool richText = false,
    Media? cover,
    List<Media> medias = const [],
    int state = taskStateWaiting}) {
  return Task._make(
      const Uuid().v4(),
      url,
      redirectUrl,
      title,
      content,
      richText,
      cover,
      medias,
      DateTime.now().millisecondsSinceEpoch,
      state);
}

String? taskCover(Task task) {
  return (task.cover != null && File(task.cover!.url).existsSync()
      ? task.cover
      : task.medias.firstWhereOrNull(
          (e) => e.type == ContentMainType.image && File(e.url).existsSync() && isImageName(e.url)))
      ?.url;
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
