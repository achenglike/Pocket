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
