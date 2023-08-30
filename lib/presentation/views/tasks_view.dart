import 'package:clipboard/clipboard.dart';
import 'package:fluro/fluro.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';
import 'package:oktoast/oktoast.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:pocket/config/application.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/presentation/cubits/tasks/tag_tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/task_download_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/url_parsing_cubit.dart';
import 'package:pocket/presentation/views/setting_view.dart';
import 'package:pocket/utils/extensions/scroll_controller_extensions.dart';
import 'package:pocket/utils/string.dart';
import 'package:shimmer/shimmer.dart';

import '../cubits/tasks/task_size_cubit.dart';
import '../cubits/tasks/tasks_state.dart';
import '../widgets/clipboard_listen_widget.dart';
import '../widgets/task_list_widget.dart';

class TasksView extends HookWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  TasksView({super.key});

  @override
  Widget build(BuildContext context) {
    final tasksCubit = BlocProvider.of<TasksCubit>(context);
    final scrollController = useScrollController();

    useEffect(() {
      scrollController.onScrollEndsListener(() {
        tasksCubit.getSuccessTasks();
      });

      return scrollController.dispose;
    }, const []);

    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: const Text(
          'Pocket',
        ),
        actions: [
          BlocBuilder<TaskDownloadCubit, TaskDownloadState>(
              builder: (_, state) {
            if (state is TaskDownloading) {
              return GestureDetector(
                onTap: () {
                  _openPendingViews(context);
                },
                child: _downProgress((state.task?.percentage ?? 0.0) / 100),
              );
            } else {
              return BlocBuilder<TaskSizeCubit, TaskSizeState>(
                  builder: (_, sizeState) {
                return BlocBuilder<UrlParsingCubit, UrlParsingState>(
                    builder: (_, parsingState) {
                  if ((sizeState.taskSize?.pending ?? 0) > 0 ||
                      parsingState.url != null) {
                    return GestureDetector(
                      onTap: () {
                        _openPendingViews(context);
                      },
                      child: Shimmer.fromColors(
                        baseColor: Colors.grey,
                        highlightColor: Colors.black,
                        child: _downProgress(0.0),
                      ),
                    );
                  } else {
                    return const SizedBox();
                  }
                });
              });
            }
          }),
          // add search button
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Application.router.navigateTo(context, "/search",
                  transition: TransitionType.inFromRight);
            },
          ),
        ],
      ),
      body: BlocBuilder<TasksCubit, TasksState>(
        builder: (_, state) {
          switch (state.runtimeType) {
            case TasksLoading:
              return const Center(child: CupertinoActivityIndicator());
            case TasksFailed:
              return const Center(child: Icon(Ionicons.refresh));
            case TasksSuccess:
              return taskGridView(
                scrollController,
                state.tasks,
                state.noMoreData,
                () async {
                  await tasksCubit.refresh();
                },
                removable: true
              );

            default:
              return const SizedBox();
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          var info = await FlutterClipboard.paste();
          var url = extractUrl(info);
          if (url == null) {
            showToast('extract url fail');
          } else {
            confirmCollect(context, info, url);
            // bool? collect = await _showConfirmDialog(context, info);
            // if (collect == true) {
            //   BlocProvider.of<UrlParsingCubit>(context).commitTaskUrl(url);
            //   showToast('collect to task');
            // }
          }
        },
        tooltip: 'Increment',
        child: const Icon(Icons.favorite),
      ),
      drawer: const NavigationDrawerView(),
    );
  }

  Widget _downProgress(double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: CircularPercentIndicator(
        radius: 10.0,
        animation: false,
        lineWidth: 3.0,
        percent: value,
        circularStrokeCap: CircularStrokeCap.butt,
        backgroundColor: Colors.grey,
        progressColor: Colors.black,
      ),
    );
  }

  Future<bool?> _showConfirmDialog(BuildContext context, String info) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          content: Text("collect link:$info?"),
          actions: <Widget>[
            TextButton(
              child: const Text("cancel"),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: const Text("ok"),
              onPressed: () {
                //关闭对话框并返回true
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
  }

  _openPendingViews(BuildContext context) {
    Application.router.navigateTo(context, "/pendings",
        transition: TransitionType.inFromRight);
  }
}

class TagTasksView extends HookWidget {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final Tag tag;

  TagTasksView(this.tag, {super.key});

  @override
  Widget build(BuildContext context) {
    final tasksCubit = BlocProvider.of<TagTasksCubit>(context);
    final scrollController = useMemoized(() => ScrollController(), []);

    useEffect(() {
      tasksCubit
        ..tag = tag
        ..getTagTasks();
      scrollController.onScrollEndsListener(() {
        tasksCubit.getTagTasks();
      });

      return scrollController.dispose;
    }, [scrollController]);

    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: Text(
          tag.name,
        ),
      ),
      body: BlocBuilder<TagTasksCubit, TasksState>(
        builder: (_, state) {
          switch (state.runtimeType) {
            case TasksLoading:
              return const Center(child: CupertinoActivityIndicator());
            case TasksFailed:
              return const Center(child: Icon(Ionicons.refresh));
            case TasksSuccess:
              return taskGridView(
                  scrollController,
                  state.tasks,
                  state.noMoreData,
                      () async {
                    await tasksCubit.refresh();
                  }
              );
            default:
              return const SizedBox();
          }
        },
      ),
    );
  }
}
