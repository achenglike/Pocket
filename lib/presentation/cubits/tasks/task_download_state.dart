// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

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
