import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/domain/repositories/database_repository.dart';

part 'tags_state.dart';

class TagsCubit extends Cubit<TagsState> {
  final DatabaseRepository _databaseRepository;

  TagsCubit(this._databaseRepository) : super(const TagsInit()) {
    _databaseRepository.allTag().listen((event) {
      emit(TagsValue(tags: event));
    });
  }

  Future<List<Tag>> taskTags(Task task) {
    return _databaseRepository.taskTags(task);
  }

  Future<void> updateTags(Task task, List<Tag> tags) {
    return _databaseRepository.taskUpdateTags(task, tags);
  }
}
