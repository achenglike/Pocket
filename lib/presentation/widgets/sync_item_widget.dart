// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:pocket/domain/models/cloud_sync_model.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/webdav/sync_pending_cubit.dart';
import 'package:pocket/utils/string.dart';
import 'package:shimmer/shimmer.dart';

class SyncItemWidget extends HookWidget {
  final SyncMedia media;
  final Future<void> Function(SyncMedia media)? onRemoteDelete;
  final Future<void> Function(SyncMedia media)? onDownload;
  final Future<void> Function(SyncMedia media)? onUpload;

  const SyncItemWidget(
      {Key? key,
      required this.media,
      this.onRemoteDelete,
      this.onDownload,
      this.onUpload})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncPendingCubit, SyncPendingState>(
        builder: (_, pendingState) {
      var pending = pendingState is SyncPendingValue &&
          pendingState.pending.indexOf(media.mediaId) > 0;
      var processing = pendingState is SyncPendingValue &&
          pendingState.pending.indexOf(media.mediaId) == 0;
      return Card(
        shadowColor: Colors.transparent,
        child: ClipRect(
          child: Slidable(
            endActionPane: ActionPane(
              motion: const ScrollMotion(),
              children: [
                if (pending || processing)
                  ...[]
                else if (media.state == syncStateSync) ...[
                  _buildRemoteDeleteAction(context),
                ] else if (media.state == syncStateCloud) ...[
                  _buildDownloadAction(context),
                  _buildRemoteDeleteAction(context),
                ] else if (media.state == syncStateLocal) ...[
                  _buildUploadAction(context),
                ]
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
                      if (media.mediaCover?.isNotEmpty ?? false)
                        _buildImage(context),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              media.mediaName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            Text(
                              fmtTime(media.createTime),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: processing
                        ? Shimmer.fromColors(
                            baseColor: Colors.grey,
                            highlightColor: Colors.black,
                            child: _stateIcon(media.state),
                          )
                        : (pending
                            ? Shimmer.fromColors(
                                baseColor: Colors.grey,
                                highlightColor: Colors.grey,
                                child: _stateIcon(media.state),
                              )
                            : _stateIcon(media.state)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  SlidableAction _buildRemoteDeleteAction(BuildContext context) {
    return SlidableAction(
      onPressed: (context) => onRemoteDelete?.call(media),
      backgroundColor: Theme.of(context).colorScheme.error,
      foregroundColor: Theme.of(context).colorScheme.onError,
      icon: Icons.delete,
      label: S.of(context).menuDeleteCloud,
      borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
    );
  }

  SlidableAction _buildDownloadAction(BuildContext context) {
    return SlidableAction(
      onPressed: (context) => onDownload?.call(media),
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      icon: Icons.download,
      label: S.of(context).menuDownload,
    );
  }

  SlidableAction _buildUploadAction(BuildContext context) {
    return SlidableAction(
      onPressed: (context) => onUpload?.call(media),
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      icon: Icons.upload,
      label: S.of(context).menuUpload,
      borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
    );
  }

  Widget _stateIcon(int state) {
    switch (state) {
      case syncStateSync:
        return const Icon(
          Icons.cloud_done,
          color: Colors.green,
        );
      case syncStateLocal:
        return const Icon(
          Icons.cloud_upload,
          color: Colors.red,
        );
      case syncStateCloud:
        return const Icon(
          Icons.cloud_download,
          color: Colors.blue,
        );
      default:
        return Container();
    }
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
          child: media.mediaCover?.startsWith("http") ?? false
              ? Image.network(
                  media.mediaCover ?? '',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return const Center(
                      child: Text(
                        '404\nNOT FOUND',
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                )
              : Image.file(
                  File(media.mediaCover ?? ''),
                  key: ValueKey<String>(uriGetFileName(media.mediaCover ?? '')),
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
}
