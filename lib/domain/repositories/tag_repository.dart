import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';


abstract class TagRepository {
  Stream<List<Tag>> allTag();

  Future<void> addTag(Tag tag);

  Future<void> deleteTag(Tag tag);

  Future<void> taskUpdateTags(Task task, List<Tag> tags);

  Future<List<Tag>> taskTags(Task task);
}
