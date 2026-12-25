// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'pending_tasks_cubit.dart';

abstract class PendingTasksState extends Equatable {
  final List<Task> tasks;

  const PendingTasksState({
    this.tasks = const [],
  });

  @override
  List<Object?> get props => [tasks];
}

class PendingTasksInit extends PendingTasksState {
  const PendingTasksInit();
}

class PendingTasksFail extends PendingTasksState {
  const PendingTasksFail();
}

class PendingTasksValue extends PendingTasksState {
  const PendingTasksValue({super.tasks});
}
