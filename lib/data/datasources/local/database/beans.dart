import 'package:isar/isar.dart';
import 'package:pocket/utils/string.dart';

part 'beans.g.dart';

@Collection()
class TagBean {
  Id get isarId => fastHash(name!);

  String? name;

  @Backlink(to: 'tags')
  final tasks = IsarLinks<TaskBean>();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TagBean && runtimeType == other.runtimeType && name == other.name;

  @override
  int get hashCode => name.hashCode;
}

@Collection()
class TaskBean {
  Id get isarId => fastHash(persistenceId!);

  String? persistenceId;

  String? title;

  DateTime? dueDate;

  int? state;

  final tags = IsarLinks<TagBean>();

  @ignore
  String? content;

  @Index(type: IndexType.value, caseSensitive: false)
  List<String> contentWords = [];
}
