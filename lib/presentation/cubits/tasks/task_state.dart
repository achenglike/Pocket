// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'task_cubit.dart';

abstract class TaskState extends Equatable {
  final Task? task;
  final Exception? error;

  const TaskState({this.task, this.error});

  @override
  List<Object?> get props => [task, error];
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskSuccess extends TaskState {
  const TaskSuccess({super.task});
}

class TaskFailed extends TaskState {
  const TaskFailed({super.error});
}
