import 'package:pocket/data/datasources/local/database/convert/bean_convert.dart';
import 'package:pocket/data/datasources/local/database_service.dart';
import 'package:pocket/data/datasources/local/spider_service.dart';
import 'package:pocket/data/datasources/local/task_service.dart';
import 'package:pocket/data/repositories/task_repository_impl.dart';
import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/domain/repositories/database_repository.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/resources/data_state.dart';


class DatabaseRepositoryImpl extends DatabaseRepository {
  final DatabaseService _databaseService;
  final TaskService _taskService;
  final SpiderService _spiderService;

  DatabaseRepositoryImpl(this._databaseService, this._taskService, this._spiderService) {
    _taskService.setUpdateTaskCallback((task) {
      _databaseService.updateTask(task.toTaskBean());
    });
    _spiderService.setParseResultCallback((task) async {
      await _databaseService.updateTask(task.toTaskBean());
      await _taskService.appendNewTask(task);
    });
    // resume pending task
    _databaseService
        .getUnFinishTask()
        .then((taskBeans) => taskBeansToTasks(_taskService, taskBeans))
        .then((tasks) => _taskService.startPendingTasks(tasks));
  }

  @override
  Stream<List<Tag>> allTag() {
    return _databaseService
        .allTag()
        .map((value) => value.map((e) => e.toTag()).toList());
  }

  @override
  Future<void> addTag(Tag tag) {
    return _databaseService.putTag(tag.toTagBean());
  }

  @override
  Future<void> deleteTag(Tag tag) {
    return _databaseService.deleteTag(tag.toTagBean());
  }

  @override
  Future<void> taskUpdateTags(Task task, List<Tag> tags) {
    return _databaseService.taskUpdateTags(
        task.toTaskBean(), tags.map((e) => e.toTagBean()).toList());
  }

  @override
  Future<DataState<List<Task>>> taskByTag(TagTaskListRequest request) async {
    try {
      var tasks = await _databaseService.taskByTag(
          request.page, request.pageSize, request.tag);
      var result = await taskBeansToTasks(_taskService, tasks);
      return DataSuccess(result);
    } on Exception catch (e, stacktrace) {
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  Future<DataState<List<Task>>> searchTask(TaskSearchRequest request) async {
    try {
      var tasks = await _databaseService.searchTask(
          request.page, request.pageSize, request.search);
      var result = await taskBeansToTasks(_taskService, tasks);
      return DataSuccess(result);
    } on Exception catch (e, stacktrace) {
      logger.e(stacktrace);
      return DataFailed(e);
    }
  }

  @override
  Future<List<Tag>> taskTags(Task task) {
    return _databaseService
        .taskTags(task.toTaskBean())
        .then((value) => value.map((e) => e.toTag()).toList());
  }
}