// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/domain/models/task_model.dart';

import '../../../domain/repositories/task_repository.dart';

part 'task_size_state.dart';

class TaskSizeCubit extends Cubit<TaskSizeState> {
  final TaskRepository _taskRepository;

  TaskSizeCubit(this._taskRepository) : super(const TaskSizeInit()) {
    _taskRepository.taskSize().listen((event) {
      emit(TaskSizeValue(taskSize: event));
    });
  }
}
