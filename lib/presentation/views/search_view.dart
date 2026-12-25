// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/tasks/search_tasks_cubit.dart';
import 'package:pocket/utils/extensions/scroll_controller_extensions.dart';

import '../cubits/tasks/tasks_state.dart';
import '../widgets/task_list_widget.dart';

class SearchView extends HookWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    final _tasksCubit = BlocProvider.of<SearchTasksCubit>(context);
    final _scrollController = useMemoized(() => ScrollController(), []);
    final _editController = useTextEditingController();
    final _focus = useState(true);

    useEffect(() {
      _scrollController.onScrollEndsListener(() {
        _tasksCubit.getTagTasks();
      });

      return () {
        _tasksCubit.reset();
        _scrollController.dispose();
      };
    }, [_scrollController]);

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
              controller: _editController,
              autofocus: _focus.value,
              decoration: const InputDecoration(
                hintText: 'Search...',
                border: InputBorder.none,
              ),
              onSubmitted: (value) {
                _focus.value = false;
                BlocProvider.of<SearchTasksCubit>(context)
                  ..word = value
                  ..refresh();
              },
              onTap: () {
                _focus.value = true;
              },
            ),
          ),
        ),
      ),
      body: BlocBuilder<SearchTasksCubit, TasksState>(
        builder: (_, state) {
          switch (state.runtimeType) {
            case TasksLoading:
              if (_editController.text.isEmpty) {
                return Center(
                  child: Text(S.of(context).pageStateEmpty),
                );
              }
              return const Center(child: CupertinoActivityIndicator());
            case TasksFailed:
              return const Center(child: Icon(Ionicons.refresh));
            case TasksSuccess:
              return taskGridView(
                  context, _scrollController, state.tasks, state.noMoreData, () async {
                await _tasksCubit.refresh();
              });

            default:
              return const SizedBox();
          }
        },
      ),
    );
  }
}
