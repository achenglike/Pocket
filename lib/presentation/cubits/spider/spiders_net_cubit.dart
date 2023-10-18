// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/utils/resources/data_state.dart';

import '../../../domain/models/spider_model.dart';
import '../../../domain/repositories/spider_repository.dart';
import '../base/base_cubit.dart';
import 'spiders_state.dart';

class SpidersNetCubit extends BaseCubit<SpidersState, List<SpiderScript>> {
  final SpiderRepository _spiderRepository;

  SpidersNetCubit(this._spiderRepository) : super(const SpidersInit(), []);

  Future<void> fetch() async {
    if (isBusy) return;
    emit(const SpidersInit());
    await run(() async {
      var response = await _spiderRepository.getNetSpiderScript();
      if (response is DataSuccess) {
        emit(SpidersValue(spiderScripts: response.data ?? []));
      } else if (response is DataFailed) {
        emit(SpidersFail(error: response.error));
      }
    });
  }

  Future<void> updateSpiderSource(String url) {
    return _spiderRepository.updateSpiderSource(url);
  }

  Future<String> getSpiderSource() => _spiderRepository.getSpiderSource();
}
