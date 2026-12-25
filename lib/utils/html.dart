// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:html/parser.dart';
import 'package:pocket/utils/logger.dart';

import 'string.dart';

String imgSrcFix(String html) {
  var document = parse(html);
  document.querySelectorAll("img").forEach((element) {
    var srcValue = element.attributes["src"];
    if (srcValue != null && srcValue.startsWith("//")) {
      element.attributes["src"] = "http:$srcValue";
    }
  });
  return document.outerHtml;
}

// parse html string and extract image url to list
List<String> extractImageUrl(String html) {
  List<String> urls = [];
  var document = parse(html);
  document.querySelectorAll("img").forEach((element) {
    var srcValue = element.attributes["src"];
    if (srcValue != null && !srcValue.startsWith("data:image")) {
      urls.add(srcValue);
    }
  });
  return urls;
}

// parse html string and extract video url to list
List<String> extractVideoUrl(String html) {
  List<String> urls = [];
  var document = parse(html);
  document.querySelectorAll("video").forEach((element) {
    urls.add(element.attributes["src"] ?? "");
  });
  return urls;
}

enum UrlMediaType { image, video, other }

/// [type] used for default file ext name
String? getFileNameFromUrl(String url,
    {UrlMediaType type = UrlMediaType.other}) {
  try {
    Uri uri = Uri.parse(url);
    List<String> pathSegments = uri.pathSegments;
    if (pathSegments.isNotEmpty) {
      String fileName = pathSegments.last;
      if (!fileName.contains(".")) {
        String defaultExt = "";
        if (type == UrlMediaType.video) {
          defaultExt = ".mp4";
        } else if (type == UrlMediaType.image) {
          defaultExt = ".jpg";
        }
        fileName = "${calculateMD5(url.replaceFirst(uri.host, ""))}$defaultExt";
      }
      return fileName;
    }
  } catch (e, stacktrace) {
    logger.e(stacktrace);
  }
  return null;
}

String base64Image(String imagePath) {
  var ext = "jpg";
  var subIndex = imagePath.lastIndexOf(".");
  if (subIndex >= 0) {
    ext = imagePath.substring(subIndex);
  }
  final bytes = File(imagePath).readAsBytesSync();
  return "data:image/$ext;base64," + base64Encode(bytes);
}
