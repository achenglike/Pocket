// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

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
      emit(FailTasksValue(tasks: event));
    }, onError: (e) {
      logger.e(e);
    });
  }
}
