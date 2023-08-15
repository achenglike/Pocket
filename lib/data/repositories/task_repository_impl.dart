import 'dart:async';

import 'package:pocket/data/datasources/local/database/convert/bean_convert.dart';
import 'package:pocket/data/datasources/local/task_service.dart';
import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/domain/repositories/task_repository.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/resources/data_state.dart';
import 'package:tuple/tuple.dart';

import '../datasources/local/database_service.dart';

class TaskRepositoryImpl extends TaskRepository {
  final TaskService taskService;
  final DatabaseService databaseService;

  TaskRepositoryImpl(this.taskService, this.databaseService);

  @override
  Future<DataState<List<Task>>> getSuccessTasks(TaskListRequest request) async {
    try {
      var tasks =
          await taskService.successTasks(request.prevId, request.pageSize);
      return DataSuccess(tasks);
    } on Exception catch (e, stacktrace) {
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  StreamController<List<Task>> pendingTaskStream() {
    return taskService.pendingTaskStream();
  }

  @override
  StreamController<List<Task>> failTaskStream() {
    return taskService.failTaskStream();
  }

  @override
  void commitTaskUrl(String url) {
    taskService.commitTaskUrl(url);
  }

  @override
  Future<DataState<Task>> taskDetail(String id) async {
    try {
      var task = await taskService.taskDetail(id);
      return DataSuccess(task);
    } on Exception catch (e) {
      return DataFailed(e);
    }
  }

  @override
  StreamController<DownNow?> downNow() {
    return taskService.downNow();
  }

  @override
  StreamController<TaskSize> taskSize() {
    return taskService.taskCount();
  }

  @override
  StreamController<String?> urlParsing() {
    return taskService.urlParsing();
  }

  @override
  StreamController<Tuple2<List<String>, List<String>>> pendingUrlStream() {
    return taskService.pendingUrlStream();
  }

  @override
  Future<void> removeTask(Task task) async {
    await databaseService.taskUpdateTags(task.toTaskBean(), []);
    return taskService.removeTask(task);
  }

  @override
  void retryTask(Task task) {
    return taskService.retryTask(task);
  }

  @override
  void removeUrl(String url) {
    return taskService.removeUrl(url);
  }

  @override
  void retryUrl(String url) {
    return taskService.retryUrl(url);
  }
}
