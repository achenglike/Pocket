import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';

import '../../../domain/repositories/task_repository.dart';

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
