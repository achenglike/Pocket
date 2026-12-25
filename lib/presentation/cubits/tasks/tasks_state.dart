// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.


import 'package:equatable/equatable.dart';
import 'package:pocket/presentation/models/task_view_model.dart';

abstract class TasksState extends Equatable {
  final List<TaskView> tasks;
  final bool noMoreData;
  final Exception? error;

  const TasksState({
    this.tasks = const [],
    this.noMoreData = true,
    this.error,
  });

  @override
  List<Object?> get props => [tasks, noMoreData, error];
}

class TasksLoading extends TasksState {
  const TasksLoading();
}

class TasksSuccess extends TasksState {
  const TasksSuccess({super.tasks, super.noMoreData});
}

class TasksFailed extends TasksState {
  const TasksFailed({super.error});
}
