import 'package:pocket/data/datasources/local/database/beans.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';

extension TagBeanConverter on TagBean {
  Tag toTag() {
    return Tag(
      isarId,
      name ?? "",
    );
  }
}

extension TagConverter on Tag {
  TagBean toTagBean() {
    return TagBean()..name = name;
  }
}

extension TaskConverter on Task {
  TaskBean toTaskBean() {
    return TaskBean()
      ..persistenceId = id
      ..title = title
      ..state = state
      ..content = content
      ..dueDate = DateTime.fromMillisecondsSinceEpoch(createTime);
  }
}
