// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:equatable/equatable.dart';

class MediaDesc with EquatableMixin {
  String id;
  String title;
  // file name not include path
  String? cover;
  int createTime;

  MediaDesc(this.id, this.title, this.cover, this.createTime);

  @override
  List<Object?> get props => [id, title, cover, createTime];

  MediaDesc.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        title = json['title'],
        cover = json['cover'],
        createTime = json['createTime'];

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'cover': cover,
        'createTime': createTime,
      };
}

const int webDAVSynchronizingUpload = 1;
const int webDAVSynchronizingDownload = 2;
const int webDAVSynchronizingRemoveCloud = 3;

class WebDAVSynchronizingPending with EquatableMixin {
  String mediaId;

  // 1: need upload sync 2:need download sync 3: remove remote media
  int syncSet;

  // local save path
  String terminalPath;

  MediaDesc mediaDesc;

  WebDAVSynchronizingPending(
      this.mediaId, this.syncSet, this.terminalPath, this.mediaDesc);

  @override
  List<Object?> get props => [mediaId, syncSet];

  static WebDAVSynchronizingPending fromJson(String content) {
    var map = jsonDecode(content);
    return WebDAVSynchronizingPending(map["mediaId"], map["syncSet"],
        map["terminalPath"], MediaDesc.fromJson(map["mediaDesc"]));
  }

  String toJson() {
    return jsonEncode({
      "mediaId": mediaId,
      "syncSet": syncSet,
      "terminalPath": terminalPath,
      "mediaDesc": mediaDesc.toJson()
    });
  }
}
