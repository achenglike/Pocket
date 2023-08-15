import 'dart:async';

import '../../data/datasources/local/spider/spider_browser.dart';
import '../../utils/resources/data_state.dart';
import '../models/spider_model.dart';

abstract class SpiderRepository {
  Future<DataState<List<SpiderScript>>> getLocalSpiderScript();

  Future<DataState<List<SpiderScript>>> getNetSpiderScript();

  Future<void> deleteLocalSpiderScript(SpiderScript script);

  Future<void> updateSpiderScript(SpiderScript script);

  Future<void> installSpiderScript(SpiderScript script);

  Future<HtmlData> getUrlContent(String url);

  Future<String> runJSCode(String jsCode, String entry, String data);

  Future<void> updateSpiderSource(String url);

  Future<String> getSpiderSource();
}
