// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:fluro/fluro.dart';
import 'package:flutter/material.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/presentation/views/about_view.dart';
import 'package:pocket/presentation/views/inbrowser_view.dart';
import 'package:pocket/presentation/views/log_view.dart';
import 'package:pocket/presentation/views/manual_html_content.dart';
import 'package:pocket/presentation/views/pending_tasks_view.dart';
import 'package:pocket/presentation/views/photo_view.dart';
import 'package:pocket/presentation/views/search_view.dart';
import 'package:pocket/presentation/views/spiders_view.dart';
import 'package:pocket/presentation/views/task_view.dart';
import 'package:pocket/presentation/views/tasks_view.dart';
import 'package:pocket/presentation/views/webdav_view.dart';
import 'package:pocket/presentation/widgets/clipboard_listen_widget.dart';


var rootHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  return ClipboardListenWidget(TasksView());
});

var tagTasksHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  String? tag = params["tag"]?.first;
  if (tag != null) {
    return TagTasksView(Tag(0, tag));
  } else {
    throw ArgumentError("tag is null");
  }
});

var pendingHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  return const PendingTasksView();
});

var spidersHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  return const SpidersView();
});

var taskHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  String? id = params["id"]?.first;
  return TaskView(id ?? "");
});

var photoViewHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  var encodeStr = params["path"]?.first ?? "";
  String decodedText = utf8.decode(base64.decode(encodeStr));
  var paths = decodedText.split("&");

  int position = int.parse(params["position"]?.first ?? "0");
  return PhotoView(paths, position);
});

var searchHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  return SearchView();
});

var logHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  return const LogView();
});

var developerHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
  return const ManualHtmlContent();
});

var browserHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
      return const InBrowserView();
    });

var aboutHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
      return AboutView();
    });

var webDAVHandler = Handler(
    handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
      return const WebDAVView();
    });
