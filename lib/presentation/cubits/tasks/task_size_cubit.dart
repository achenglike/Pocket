import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/domain/models/task_model.dart';

import '../../../domain/repositories/task_repository.dart';

part 'task_size_state.dart';

class TaskSizeCubit extends Cubit<TaskSizeState> {
  final TaskRepository _taskRepository;

  TaskSizeCubit(this._taskRepository) : super(const TaskSizeInit()) {
    _taskRepository.taskSize().stream.listen((event) {
      emit(TaskSizeValue(taskSize: event));
    });
  }
}
