// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';

import '../../../domain/repositories/task_repository.dart';

part 'url_parsing_state.dart';

class UrlParsingCubit extends Cubit<UrlParsingState> {
  final SpiderRepository _spiderRepository;

  UrlParsingCubit(this._spiderRepository) : super(const UrlParsingNone()) {
    _spiderRepository.urlParsing().stream.listen((event) {
      event == null ? emit(const UrlParsingNone()) : emit(UrlParsingNow(event));
    });
  }

  void commitTaskUrl(String url) {
    _spiderRepository.commitTaskUrl(url);
  }
}
