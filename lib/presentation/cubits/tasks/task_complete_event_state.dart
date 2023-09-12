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
