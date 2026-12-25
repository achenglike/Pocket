// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:intl/intl.dart';
import 'package:pocket/utils/logger.dart';

String calculateMD5(String input) {
  return md5.convert(utf8.encode(input)).toString();
}

String? extractUrl(String info) {
  try {
    RegExp urlRegex = RegExp(
        r'https?://(www\.)?[-a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_+.~#?&//=]*)');
    Iterable<RegExpMatch> matches = urlRegex.allMatches(info);
    return matches.first.group(0);
  } catch (e) {
    logger.e("extract url fail", e);
    return null;
  }
}

bool isImageName(String url) {
  final regex = RegExp(r'(jpg|jpeg|png|webp|gif|bmp)');
  return regex.hasMatch(url);
}

bool isVideoUrl(String url) {
  return url.endsWith(".mp4"); // todo improve
}

DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

String fmtTime(int milliseconds) {
  DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(milliseconds);
  return _dateFormat.format(dateTime);
}

/// FNV-1a 64bit hash algorithm optimized for Dart Strings
int fastHash(String string) {
  var hash = 0xcbf29ce484222325;

  var i = 0;
  while (i < string.length) {
    final codeUnit = string.codeUnitAt(i++);
    hash ^= codeUnit >> 8;
    hash *= 0x100000001b3;
    hash ^= codeUnit & 0xFF;
    hash *= 0x100000001b3;
  }

  return hash;
}

String uriGetFileName(String url) {
  var uri = Uri.parse(url);
  return uri.pathSegments.last;
}