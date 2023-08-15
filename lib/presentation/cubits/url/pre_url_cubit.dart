import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/repositories/task_repository.dart';

part 'pre_url_state.dart';

class PreUrlCubit extends Cubit<PreUrlState> {
  final TaskRepository _taskRepository;

  PreUrlCubit(this._taskRepository) : super(const PreUrlInit()) {
    _taskRepository.pendingUrlStream().stream.listen((event) {
      emit(PreUrlValue(pending: event.item1, fail: event.item2));
    });
  }

  removeUrl(String url) {
    _taskRepository.removeUrl(url);
  }

  retryUrl(String url) {
    _taskRepository.retryUrl(url);
  }
}
