import 'package:pocket/domain/models/tag_model.dart';

class PageRequest {
  final int page;
  final int pageSize;

  PageRequest(this.page, this.pageSize);
}

class TaskListRequest {
  final String? prevId;
  final int pageSize;

  TaskListRequest(this.prevId, this.pageSize);
}

class TagTaskListRequest {
  final int page;
  final int pageSize;
  final Tag? tag;

  TagTaskListRequest(this.page, this.pageSize, {this.tag});
}

class TaskSearchRequest {
  final int page;
  final int pageSize;
  final String search;

  TaskSearchRequest(this.page, this.pageSize, this.search);
}