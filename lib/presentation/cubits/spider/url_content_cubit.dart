// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/datasources/local/spider/spider_browser.dart';
import '../../../domain/repositories/spider_repository.dart';

part 'url_content_state.dart';

class UrlContentCubit extends Cubit<UrlContentState> {
  final SpiderRepository _spiderRepository;

  UrlContentCubit(this._spiderRepository) : super(UrlContentInit());

  Future<HtmlData> urlContent(String url) async {
    return _spiderRepository.getUrlContent(url);
  }

  Future<String> runJSCode(String jsCode, String entry, String data) async {
    return _spiderRepository.runJSCode(jsCode, entry, data);
  }
}
