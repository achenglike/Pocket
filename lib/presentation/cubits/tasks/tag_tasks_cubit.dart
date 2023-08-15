import 'package:pocket/domain/models/requests/task_list_request.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/repositories/database_repository.dart';
import 'package:pocket/presentation/cubits/base/base_cubit.dart';

import '../../../domain/models/task_model.dart';
import '../../../utils/resources/data_state.dart';
import 'tasks_state.dart';

class TagTasksCubit extends BaseCubit<TasksState, List<Task>> {
  final DatabaseRepository _databaseRepository;
  final defaultPageSize = 20;

  TagTasksCubit(this._databaseRepository) : super(const TasksLoading(), []);

  int _page = 0;
  Tag? tag;

  void setTag(Tag tag) {
    this.tag = tag;
  }

  Future<void> getTagTasks() async {
    if (isBusy) return;
    if (state is TasksSuccess && state.noMoreData) return;
    await run(() async {
      final DataState<List<Task>> response = await _databaseRepository
          .taskByTag(TagTaskListRequest(_page, defaultPageSize, tag: tag));
      if (response is DataSuccess) {
        final tasks = response.data;
        final noMoreData = (tasks?.length ?? 0) < defaultPageSize;

        data.addAll(tasks ?? []);
        _page++;
        emit(TasksSuccess(tasks: data, noMoreData: noMoreData));
      } else if (response is DataFailed) {
        emit(TasksFailed(error: response.error));
      }
    });
  }

  Future<void> refresh() async {
    if (isBusy) return;
    data.clear();
    _page = 0;
    emit(const TasksLoading());
    await getTagTasks();
  }
}
