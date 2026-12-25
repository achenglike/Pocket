// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/domain/repositories/task_repository.dart';
import 'package:pocket/utils/logger.dart';

part 'task_complete_event_state.dart';

class TaskCompleteEventCubit extends Cubit<TaskCompleteEventState> {
  final TaskRepository _taskRepository;

  TaskCompleteEventCubit(this._taskRepository)
      : super(TaskCompleteEventInitial()) {
    _taskRepository.completeTaskEvent().stream.listen((event) {
      emit(TaskCompleteEventValue(event));
    });
  }
}
