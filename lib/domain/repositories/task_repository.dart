import 'dart:async';

import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:tuple/tuple.dart';

import '../../utils/resources/data_state.dart';

abstract class TaskRepository {
  Future<DataState<List<Task>>> getSuccessTasks(TaskListRequest request);

  void commitTaskUrl(String url);

  Future<DataState<Task>> taskDetail(String id);

  StreamController<DownNow?> downNow();

  StreamController<TaskSize> taskSize();

  StreamController<List<Task>> pendingTaskStream();

  StreamController<List<Task>> failTaskStream();

  StreamController<String?> urlParsing();

  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream();

  Future<void> removeTask(Task task);

  void retryTask(Task task);

  void removeUrl(String url);

  void retryUrl(String url);
}
