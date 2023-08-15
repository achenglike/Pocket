import 'dart:async';

import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';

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
