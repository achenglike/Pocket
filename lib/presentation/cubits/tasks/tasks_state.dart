
import 'package:equatable/equatable.dart';
import 'package:pocket/domain/models/task_model.dart';

abstract class TasksState extends Equatable {
  final List<Task> tasks;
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
