// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:equatable/equatable.dart';

class MediaDesc with EquatableMixin {
  String id;
  String title;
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

class WebDAVSyncState with EquatableMixin {
  String mediaId;

  // 0:sync 1:only cloud  2:only local
  int syncSet;

  WebDAVSyncState(this.mediaId, this.syncSet);

  @override
  List<Object?> get props => [mediaId, syncSet];

  static WebDAVSyncState fromJson(String content) {
    var map = jsonDecode(content);
    return WebDAVSyncState(map["mediaId"], map["syncSet"]);
  }

  String toJson() {
    return jsonEncode({"mediaId": mediaId, "syncSet": syncSet});
  }
}

extension SyncMediaStateConvert on WebDAVSyncState {
  int get syncMediaState => syncSet;
}
