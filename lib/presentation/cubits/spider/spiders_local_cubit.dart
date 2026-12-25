// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/domain/models/spider_model.dart';

import '../../../domain/repositories/spider_repository.dart';
import '../../../utils/resources/data_state.dart';
import '../base/base_cubit.dart';
import 'spiders_state.dart';

class SpidersLocalCubit extends BaseCubit<SpidersState, List<SpiderScript>> {
  final SpiderRepository _spiderRepository;

  SpidersLocalCubit(this._spiderRepository) : super(const SpidersInit(), []);

  Future<void> fetch({bool init = true}) async {
    if (isBusy) return;
    if (init){
      emit(const SpidersInit());
    }
    await run(() async {
      var response = await _spiderRepository.getLocalSpiderScript();
      if (response is DataSuccess) {
        emit(SpidersValue(spiderScripts: response.data ?? []));
      } else if (response is DataFailed) {
        emit(SpidersFail(error: response.error));
      }
    });
  }

  Future<void> delete(SpiderScript e) {
    return _spiderRepository
        .deleteLocalSpiderScript(e)
        .then((value) => fetch(init: false));
  }

  Future<void> update(SpiderScript e) {
    return _spiderRepository.updateSpiderScript(e).then((value) => fetch(init: false));
  }

  Future<void> install(SpiderScript e) {
    return _spiderRepository.installSpiderScript(e).then((value) => fetch(init: false));
  }
}
