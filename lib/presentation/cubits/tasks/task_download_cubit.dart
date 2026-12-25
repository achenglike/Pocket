// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/models/task_model.dart';
import '../../../domain/repositories/task_repository.dart';

part 'task_download_state.dart';

class TaskDownloadCubit extends Cubit<TaskDownloadState> {
  final TaskRepository _taskRepository;

  TaskDownloadCubit(this._taskRepository)
      : super(const TaskDownloadNo()) {
    _taskRepository.downNow().stream.listen((event) {
      if (event != null) {
        emit(TaskDownloading(event));
        if (event.percentage == 100) {
          emit(TaskDownloadFinish(event));
        }
      } else {
        emit(const TaskDownloadNo());
      }
    });
  }
}
