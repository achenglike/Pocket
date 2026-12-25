// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';


class Asset {
  String name;
  String browserDownloadUrl;


  Asset({
    required this.name,
    required this.browserDownloadUrl,
  });


  static Asset fromJson(Map map) {
    return Asset(
      name: map["name"],
      browserDownloadUrl: map["browser_download_url"],
    );
  }

  String toJson() {
    return jsonEncode({
      "name": name,
      "browser_download_url": browserDownloadUrl,
    });
  }
}

class Version {
  int id;
  String tagName;
  String name;
  String body;
  String publishedAt;
  List<Asset> assets;


  Version({
    required this.id,
    required this.tagName,
    required this.name,
    required this.body,
    required this.publishedAt,
    this.assets = const [],
  });

  static Version fromJson(Map map) {
    return Version(
      id: map["id"],
      name: map["name"],
      tagName: map["tag_name"],
      body: map["body"],
      publishedAt: map["published_at"],
      assets: List<Asset>.from(
          (map['assets'] as List? ?? []).map((e) => Asset.fromJson(e))),
    );
  }

  String toJson() {
    return jsonEncode({
      "id": id,
      "name": name,
      "tag_name": tagName,
      "body": body,
      "published_at": publishedAt,
      'medias': assets.map((e) => e.toJson()).toList(),
    });
  }
}
