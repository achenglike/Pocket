// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'task_complete_event_cubit.dart';

abstract class TaskCompleteEventState extends Equatable {
  final Task? task;

  const TaskCompleteEventState({this.task});

  @override
  List<Object?> get props => [task];
}

class TaskCompleteEventInitial extends TaskCompleteEventState {}

class TaskCompleteEventValue extends TaskCompleteEventState {
  const TaskCompleteEventValue(Task task) : super(task: task);
}
