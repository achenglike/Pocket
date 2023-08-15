import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../domain/repositories/task_repository.dart';

part 'url_parsing_state.dart';

class UrlParsingCubit extends Cubit<UrlParsingState> {
  final TaskRepository _taskRepository;

  UrlParsingCubit(this._taskRepository) : super(const UrlParsingNone()) {
    _taskRepository.urlParsing().stream.listen((event) {
      event == null ? emit(const UrlParsingNone()) : emit(UrlParsingNow(event));
    });
  }
}
