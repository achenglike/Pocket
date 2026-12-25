// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';

part 'pre_url_state.dart';

class PreUrlCubit extends Cubit<PreUrlState> {
  final SpiderRepository _spiderRepository;

  PreUrlCubit(this._spiderRepository) : super(const PreUrlInit()) {
    _spiderRepository.pendingUrlStream().stream.listen((event) {
      emit(PreUrlValue(pending: event.item1, fail: event.item2));
    });
  }

  removeUrl(String url) {
    _spiderRepository.removeUrl(url);
  }

  retryUrl(String url) {
    _spiderRepository.retryUrl(url);
  }
}
