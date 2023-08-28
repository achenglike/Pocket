import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/utils/logger.dart';

import '../../../domain/models/task_model.dart';
import '../../../domain/repositories/task_repository.dart';

part 'fail_tasks_state.dart';

class FailTasksCubit extends Cubit<FailTasksState> {
  final TaskRepository _taskRepository;

  FailTasksCubit(this._taskRepository) : super(const FailTasksInit()) {
    _taskRepository.failTaskStream().listen((event) {
      logger.e("find fail tasks: $event");
      emit(FailTasksValue(tasks: event));
    });
  }
}
