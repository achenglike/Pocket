// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'task_size_cubit.dart';

abstract class TaskSizeState extends Equatable {
  final TaskSize? taskSize;

  const TaskSizeState({this.taskSize});

  @override
  List<Object?> get props => [taskSize];
}

class TaskSizeInit extends TaskSizeState {
  const TaskSizeInit() : super(taskSize: null);
}

class TaskSizeValue extends TaskSizeState {
  const TaskSizeValue({super.taskSize});
}
