// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/tasks/fail_tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/pending_tasks_cubit.dart';
import 'package:pocket/presentation/cubits/url/pre_url_cubit.dart';
import 'package:pocket/presentation/widgets/task_item_widget.dart';
import 'package:pocket/presentation/widgets/url_item_widget.dart';

import '../../domain/models/task_model.dart';

class PendingTasksView extends HookWidget {
  const PendingTasksView({super.key});

  @override
  Widget build(BuildContext context) {
    final scrollController = useMemoized(() => ScrollController(), []);

    useEffect(() {
      return scrollController.dispose;
    }, [scrollController]);

    return Scaffold(
      appBar: AppBar(
          title: Text(
        S.of(context).titleTasks,
      )),
      body: BlocBuilder<PreUrlCubit, PreUrlState>(
        builder: (_, preUrlState) {
          return BlocBuilder<FailTasksCubit, FailTasksState>(
              builder: (_, failState) {
            return BlocBuilder<PendingTasksCubit, PendingTasksState>(
              builder: (_, state) {
                if (preUrlState.runtimeType == PreUrlInit &&
                    state.runtimeType == PendingTasksInit) {
                  return const Center(child: CupertinoActivityIndicator());
                } else if (state.runtimeType == PendingTasksFail) {
                  return Center(
                    child: Text(S.of(context).pagePageStateFail),
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: _buildTasks(
                      scrollController,
                      preUrlState.pending,
                      preUrlState.fail,
                      state.tasks,
                      failState.tasks,
                      context,
                    ),
                  );
                }
              },
            );
          });
        },
      ),
    );
  }

  Widget _buildTasks(
      ScrollController scrollController,
      List<String> pendingUrl,
      List<String> failedUrl,
      List<Task> tasks,
      List<Task> failedTasks,
      BuildContext context) {
    if (pendingUrl.isEmpty &&
        failedUrl.isEmpty &&
        tasks.isEmpty &&
        failedTasks.isEmpty) {
      return Center(
        child: Text(S.of(context).pagePageStateEmpty),
      );
    }

    return CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (pendingUrl.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 16),
              child: Text(
                S.of(context).urlStatePending,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = pendingUrl[index];
              return UrlItemWidget(
                url: item,
                fail: false,
                onRemove: (e) =>
                    {BlocProvider.of<PreUrlCubit>(context).removeUrl(e)},
              );
            },
            childCount: pendingUrl.length,
          ),
        ),
        if (tasks.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 16),
              child: Text(
                S.of(context).taskStatePending,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = tasks[index];
              return PendingItemWidget(
                task: item,
                fail: false,
                onRemove: (e) => {
                  BlocProvider.of<PendingTasksCubit>(context).removeTask(e),
                },
              );
            },
            childCount: tasks.length,
          ),
        ),
        if (failedUrl.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 16),
              child: Text(
                S.of(context).urlStateFail,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = failedUrl[index];
              return UrlItemWidget(
                  url: item,
                  fail: true,
                  onRemove: (e) =>
                      {BlocProvider.of<PreUrlCubit>(context).removeUrl(e)},
                  onRetry: (e) => {
                        BlocProvider.of<PreUrlCubit>(context).retryUrl(e),
                      });
            },
            childCount: failedUrl.length,
          ),
        ),
        if (failedTasks.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 16),
              child: Text(
                S.of(context).taskStateFail,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = failedTasks[index];
              return PendingItemWidget(
                task: item,
                fail: true,
                onRemove: (e) => {
                  BlocProvider.of<PendingTasksCubit>(context).removeTask(e),
                },
                onRetry: (e) => {
                  BlocProvider.of<PendingTasksCubit>(context).retryTask(e),
                }
              );
            },
            childCount: failedTasks.length,
          ),
        ),
      ],
    );
  }
}

class _ZipWrapper {
  dynamic data;
  bool failed;

  _ZipWrapper(this.data, {this.failed = false});
}
