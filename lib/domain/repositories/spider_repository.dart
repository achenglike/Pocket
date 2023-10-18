// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';

import 'package:tuple/tuple.dart';

import '../../data/datasources/local/spider/spider_browser.dart';
import '../../utils/resources/data_state.dart';
import '../models/spider_model.dart';

abstract class SpiderRepository {
  Future<DataState<List<SpiderScript>>> getLocalSpiderScript();

  Future<DataState<List<SpiderScript>>> getNetSpiderScript();

  Future<void> deleteLocalSpiderScript(SpiderScript script);

  Future<void> updateSpiderScript(SpiderScript script);

  Future<void> installSpiderScript(SpiderScript script);

  StreamController<String?> urlParsing();

  void commitTaskUrl(String url);

  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream();

  void removeUrl(String url);

  void retryUrl(String url);

  Future<HtmlData> getUrlContent(String url);

  Future<String> runJSCode(String jsCode, String entry, String data);

  Future<void> updateSpiderSource(String url);

  Future<String> getSpiderSource();
}
