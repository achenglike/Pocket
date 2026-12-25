// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';

class SpiderScript {
  String id;
  String name;
  String description;
  String triggerRegex;
  String parseAsset;
  String entryMethod;
  String updateTime;
  int versionCode;
  int weight;
  String? localPath;

  SpiderScript({
    required this.id,
    required this.name,
    required this.description,
    required this.triggerRegex,
    required this.parseAsset,
    required this.entryMethod,
    required this.updateTime,
    required this.versionCode,
    this.weight = 0,
  });

  static SpiderScript fromJson(String content) {
    var map = jsonDecode(content);
    return SpiderScript(
      id: map["id"],
      name: map["name"],
      description: map["description"],
      triggerRegex: map["triggerRegex"],
      parseAsset: map["parseAsset"],
      entryMethod: map["entryMethod"],
      updateTime: map["updateTime"],
      versionCode: map["versionCode"],
    );
  }

  String toJson() {
    return jsonEncode({
      "id": id,
      "name": name,
      "description": description,
      "triggerRegex": triggerRegex,
      "parseAsset": parseAsset,
      "entryMethod": entryMethod,
      "updateTime": updateTime,
      "versionCode": versionCode,
    });
  }
}


enum SpiderInitStatus {
  initializing,
  success,
  error,
}

class SpiderInitResult {
  final SpiderInitStatus status;
  final Object? error;

  const SpiderInitResult._(this.status, {this.error});

  static SpiderInitResult initializing() {
    return const SpiderInitResult._(SpiderInitStatus.initializing);
  }

  static SpiderInitResult success() {
    return const SpiderInitResult._(SpiderInitStatus.success);
  }

  static SpiderInitResult fail(Object error) {
    return SpiderInitResult._(SpiderInitStatus.error, error: error);
  }
}