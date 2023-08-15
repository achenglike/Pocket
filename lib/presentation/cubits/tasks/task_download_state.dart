part of 'task_download_cubit.dart';

abstract class TaskDownloadState extends Equatable {
  final DownNow? task;

  const TaskDownloadState({this.task});

  @override
  List<Object?> get props => [task];
}

class TaskDownloadNo extends TaskDownloadState {
  const TaskDownloadNo();
}

class TaskDownloading extends TaskDownloadState {
  const TaskDownloading(DownNow task) : super(task: task);
}

class TaskDownloadFinish extends TaskDownloadState {
  const TaskDownloadFinish(DownNow task) : super(task: task);
}
