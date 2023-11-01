// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';
import 'dart:math';

import 'package:blur/blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_js/quickjs/ffi.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/setting/nsfw_blur_cubit.dart';
import 'package:pocket/presentation/models/task_view_model.dart';
import 'package:pocket/utils/string.dart';

import '../../domain/models/task_model.dart';
import '../cubits/tasks/task_download_cubit.dart';

class TaskGridItemWidget extends HookWidget {
  final TaskView task;
  final void Function(TaskView task)? onTaskPressed;
  final void Function(TaskView task)? onLongPressed;

  const TaskGridItemWidget({
    Key? key,
    required this.task,
    this.onTaskPressed,
    this.onLongPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTaskPressed?.call(task),
      onLongPress: () => onLongPressed?.call(task),
      child: Card(
        child: Column(
          children: [
            if (task.cover != null)
              ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12.0),
                    topRight: Radius.circular(12.0)),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                  ),
                  child: AspectRatio(
                    aspectRatio: task.coverHeight <= 0
                        ? 16.0 / 9.0
                        : max(0.3, task.coverWidth / task.coverHeight),
                    child: _buildBlur(context),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlur(BuildContext context) {
    if (task.blur) {
      return BlocBuilder<NsfwBlurCubit, NsfwBlurState>(
        builder: (_, state) {
          return Blur(
              blur: state.blur,
              blurColor: Theme.of(context).primaryColor,
              child: _cover());
        },
      );
    } else {
      return _cover();
    }
  }

  Image _cover() {
    return Image.file(
      File(task.cover ?? ''),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return const Center(
          child: Text(
            '404\nNOT FOUND',
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
}

class PendingItemWidget extends HookWidget {
  final Task task;
  final bool fail;
  final void Function(Task task)? onRemove;
  final void Function(Task task)? onRetry;

  const PendingItemWidget({
    Key? key,
    required this.task,
    this.fail = false,
    this.onRemove,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shadowColor: Colors.transparent,
      child: ClipRect(
        child: Slidable(
          key: UniqueKey(),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              if (fail && onRetry != null)
                SlidableAction(
                  onPressed: (context) => _onRetry(),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  icon: Icons.refresh,
                  label: S.of(context).menuRetry,
                ),
              SlidableAction(
                onPressed: (context) => _onRemove(),
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
                icon: Icons.delete,
                label: S.of(context).menuDelete,
                borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(8),
                    bottomRight: Radius.circular(8)),
              ),
            ],
          ),
          child: Container(
            height: 88,
            padding: const EdgeInsetsDirectional.only(
                start: 8, top: 8, end: 24, bottom: 8),
            child: Stack(
              children: [
                Row(
                  children: [
                    if (_cover(task) != null) _buildImage(context),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          Text(
                            _desc(task),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            fmtTime(task.createTime),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                BlocBuilder<TaskDownloadCubit, TaskDownloadState>(
                  builder: (context, state) {
                    if (state is TaskDownloading &&
                        state.task?.task.id == task.id) {
                      return Positioned(
                        child: LinearPercentIndicator(
                          lineHeight: 2.0,
                          percent: (state.task?.percentage ?? 0.0) / 100,
                          progressColor: Colors.black,
                          backgroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(horizontal: 0.0),
                        ),
                        bottom: 0,
                        left: 0,
                        right: 0,
                      );
                    } else {
                      return Container();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.08),
          ),
          child: Image.network(
            _cover(task) ?? '',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return const Center(
                child: Text(
                  '404\nNOT FOUND',
                  textAlign: TextAlign.center,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _onRemove() {
    if (onRemove != null) {
      onRemove?.call(task);
    }
  }

  void _onRetry() {
    if (onRetry != null) {
      onRetry?.call(task);
    }
  }
}

String _desc(Task task) {
  return task.richText ? task.content.sample() : task.content.sample();
}

String? _cover(Task task) {
  return (task.cover != null && File(task.cover!.url).existsSync()
      ? task.cover
      : task.medias.firstWhereOrNull(
          (e) => e.type == ContentMainType.image && File(e.url).existsSync() && isImageUrl(e.url)))
      ?.url;
}

extension _StringX on String {
  String sample() {
    return Bidi.stripHtmlIfNeeded(this).trimLeft();
  }
}
