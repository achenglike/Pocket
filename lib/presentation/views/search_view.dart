import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pocket/presentation/cubits/tasks/search_tasks_cubit.dart';
import 'package:pocket/utils/extensions/scroll_controller_extensions.dart';

import '../cubits/tasks/tasks_state.dart';
import '../widgets/task_list_widget.dart';

class SearchView extends HookWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final tasksCubit = BlocProvider.of<SearchTasksCubit>(context);
    final scrollController = useMemoized(() => ScrollController(), []);
    final editController = useTextEditingController();

    useEffect(() {
      scrollController.onScrollEndsListener(() {
        tasksCubit.getTagTasks();
      });

      return scrollController.dispose;
    }, [scrollController]);

    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        leadingWidth: 28,
        title: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              color: Colors.grey[200],
            ),
            child: TextField(
              controller: editController,
              decoration: const InputDecoration(
                hintText: 'Search...',
                border: InputBorder.none,
              ),
              onSubmitted: (value) {
                BlocProvider.of<SearchTasksCubit>(context)
                  ..word = value
                  ..refresh();
              },
            ),
          ),
        ),
      ),
      body: BlocBuilder<SearchTasksCubit, TasksState>(
        builder: (_, state) {
          switch (state.runtimeType) {
            case TasksLoading:
              if (editController.text.isEmpty) {
                return const Center(
                  child: Text('no data'),
                );
              }
              return const Center(child: CupertinoActivityIndicator());
            case TasksFailed:
              return const Center(child: Icon(Ionicons.refresh));
            case TasksSuccess:
              return taskGridView(
                  scrollController, state.tasks, state.noMoreData, () async {
                await tasksCubit.refresh();
              });

            default:
              return const SizedBox();
          }
        },
      ),
    );
  }
}
