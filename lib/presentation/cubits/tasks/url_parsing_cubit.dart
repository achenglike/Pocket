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
