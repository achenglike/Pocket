// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';

import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';
import 'package:tuple/tuple.dart';

import '../../utils/logger.dart';
import '../../utils/resources/data_state.dart';
import '../datasources/local/spider/spider_browser.dart';
import '../datasources/local/spider_service.dart';

class SpiderRepositoryImpl extends SpiderRepository {
  final SpiderService spiderService;

  SpiderRepositoryImpl(this.spiderService);

  @override
  Future<DataState<List<SpiderScript>>> getNetSpiderScript() async {
    try {
      var spiders = await spiderService.getNetSpiderScript();
      return DataSuccess(spiders);
    } on Exception catch (e, stacktrace) {
      logger.e(e);
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }


  @override
  Future<DataState<List<SpiderScript>>> getLocalSpiderScript() async {
    try {
      var spiders = await spiderService.getLocalSpiderScript();
      return DataSuccess(spiders);
    } on Exception catch (e, stacktrace) {
      logger.e(e);
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  Future<void> deleteLocalSpiderScript(SpiderScript script) {
    return spiderService.deleteLocalSpiderScript(script);
  }

  @override
  Future<void> installSpiderScript(SpiderScript script) {
    return spiderService.installSpiderScript(script);
  }

  @override
  Future<void> updateSpiderScript(SpiderScript script) {
    return spiderService.updateSpiderScript(script);
  }

  @override
  StreamController<String?> urlParsing() {
    return spiderService.urlParsing();
  }

  @override
  void commitTaskUrl(String url) {
    spiderService.commitTaskUrl(url);
  }

  @override
  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return spiderService.pendingUrlStream();
  }

  @override
  void removeUrl(String url) {
    return spiderService.removeUrl(url);
  }

  @override
  void retryUrl(String url) {
    return spiderService.retryUrl(url);
  }

  @override
  Future<HtmlData> getUrlContent(String url) {
    return spiderService.getUrlContent(url);
  }

  @override
  Future<String> runJSCode(String jsCode, String entry, String data) {
    return spiderService.runJSCode(jsCode, entry, data);
  }

  @override
  Future<void> updateSpiderSource(String url) {
    return spiderService.updateSpiderSource(url);
  }

  @override
  Future<String> getSpiderSource() {
    return spiderService.getSpiderSource();
  }
}
