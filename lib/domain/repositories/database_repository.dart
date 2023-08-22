import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';

import '../../utils/resources/data_state.dart';


abstract class DatabaseRepository {
  Stream<List<Tag>> allTag();

  Future<void> addTag(Tag tag);

  Future<void> deleteTag(Tag tag);

  Future<void> taskUpdateTags(Task task, List<Tag> tags);

  Future<DataState<List<Task>>> taskByTag(TagTaskListRequest request);

  Future<DataState<List<Task>>> searchTask(TaskSearchRequest request);

  Future<List<Tag>> taskTags(Task task);
}
