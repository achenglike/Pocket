// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:fluro/fluro.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:pocket/config/application.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/models/task_view_model.dart';

import '../cubits/tasks/tasks_cubit.dart';
import 'task_item_widget.dart';

Widget taskGridView(
  BuildContext context,
  ScrollController scrollController,
  List<TaskView> tasks,
  bool noMoreData,
  Future<void> Function() onRefresh,
  { bool removable = false}
) {
  return Stack(
    children: [
      if (tasks.isEmpty)
        Center(
          child: Text(S.of(context).pageStateEmpty),
        ),
      RefreshIndicator(
        onRefresh: onRefresh,
        child: Padding(
          padding: const EdgeInsets.only(left: 8, right: 8),
          child: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverMasonryGrid.extent(
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                maxCrossAxisExtent: 300,
                // Set your desired maximum width here
                childCount: tasks.length,
                itemBuilder: (context, index) {
                  if (index >= tasks.length) {
                    return const SizedBox();
                  } else {
                    return TaskGridItemWidget(
                      key: Key(tasks[index].id),
                      task: tasks[index],
                      onTaskPressed: (e) => {
                        Application.router.navigateTo(
                            context, "/detail_task/${e.id}",
                            transition: TransitionType.inFromRight)
                      },
                      onLongPressed: (e) {
                        if (!removable) {
                          return;
                        }
                        showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text(S.of(context).taskDeleteTitle),
                                content: Text(S.of(context).taskDeleteContent),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                      BlocProvider.of<TasksCubit>(context)
                                          .removeTask(e);
                                    },
                                    child: Text(MaterialLocalizations.of(context).okButtonLabel),
                                  ),
                                ],
                              );
                            });
                      },
                    );
                  }
                },
              ),
              if (!noMoreData)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 14, bottom: 32),
                    child: CupertinoActivityIndicator(),
                  ),
                )
            ],
          ),
        ),
      ),
    ],
  );
}
