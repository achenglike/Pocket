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
