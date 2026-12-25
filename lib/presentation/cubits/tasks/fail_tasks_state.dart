// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'fail_tasks_cubit.dart';

abstract class FailTasksState extends Equatable {
  final List<Task> tasks;

  const FailTasksState({
    this.tasks = const [],
  });

  @override
  List<Object?> get props => [tasks];
}

class FailTasksInit extends FailTasksState {
  const FailTasksInit();
}

class FailTasksValue extends FailTasksState {
  const FailTasksValue({super.tasks});
}
