import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pocket/config/routes.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/presentation/cubits/tag/tags_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/task_cubit.dart';
import 'package:pocket/presentation/views/select_tag_view.dart';
import 'package:pocket/presentation/widgets/task_detail_widget.dart';
import 'package:pocket/utils/extensions/task_type_extensions.dart';

import '../../domain/models/task_model.dart';

class TaskView extends HookWidget {
  final String noteId;

  const TaskView(this.noteId, {super.key});

  @override
  Widget build(BuildContext context) {
    final tasksCubit = BlocProvider.of<TaskCubit>(context);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        tasksCubit.getTask(noteId);
      });
      return () => {
            tasksCubit.reset(),
          };
    }, []);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (_, state) {
          return Stack(
            children: [_buildBody(state), _buildHead(state, context)],
          );
        },
      ),
    );
  }

  Widget _buildHead(TaskState state, BuildContext context) {
    return SizedBox(
      child: AppBar(
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              if (state.task != null) {
                _showTagBottomSheet(state.task!, context);
              }
            },
            icon: const Icon(
              Ionicons.pricetag_outline,
            ),
          ),
          IconButton(
            onPressed: () => openUrl(state.task?.url ?? ""),
            icon: const Icon(
              Ionicons.chevron_forward_circle_outline,
            ),
          ),
        ],
      ),
      height: MediaQuery.of(context).viewPadding.top + kToolbarHeight,
    );
  }

  void _showTagBottomSheet(Task task, BuildContext context) {
    List<Tag> tags = [];
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SelectTagView(task, tags);
      },
    ).whenComplete(() {
      BlocProvider.of<TagsCubit>(context).updateTags(task, tags);
    });
  }

  Widget _buildBody(TaskState state) {
    switch (state.runtimeType) {
      case TaskLoading:
        return const Center(child: CupertinoActivityIndicator());
      case TaskFailed:
        return const Center(child: Icon(Ionicons.refresh));
      case TaskSuccess:
        Task task = state.task!;
        return task.viewType == TaskViewType.richText
            ? TaskDetailHtmlWidget(task)
            : DetailWidget(task);
        // switch (task.viewType) {
        //   case TaskViewType.video:
        //     return TaskDetailVideoWidget(task);
        //   case TaskViewType.richText:
        //     return TaskDetailHtmlWidget(task);
        //   case TaskViewType.fullImage:
        //     return TaskDetailFullImageWidget(task);
        //   case TaskViewType.normal:
        //     return TaskDetailNormalWidget(task);
        //   case TaskViewType.mixedFull:
        //     return TaskDetailMixedWidget(task);
        //   case TaskViewType.mixedNormal:
        //     return TaskDetailMixedNormalWidget(task);
        // }
      default:
        return const SizedBox();
    }
  }
}
