import 'package:pocket/domain/models/tag_model.dart';

class TaskListRequest {
  final String prevId;
  final int pageSize;
  final String? search;

  TaskListRequest(this.prevId, this.pageSize, {this.search});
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