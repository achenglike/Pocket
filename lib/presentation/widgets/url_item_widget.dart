// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:pocket/generated/l10n.dart';

class UrlItemWidget extends HookWidget {
  final String url;
  final bool fail;
  final void Function(String url)? onRemove;
  final void Function(String url)? onRetry;

  const UrlItemWidget({
    Key? key,
    required this.url,
    this.fail = false,
    this.onRemove,
    this.onRetry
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
            height: 56,
            padding: const EdgeInsetsDirectional.only(
                start: 16, top: 8, end: 16, bottom: 8),
            child: Row(
              children: [
                Expanded(
                    child: Text(
                      url,
                      style: Theme.of(context).textTheme.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ))
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onRemove() {
    if (onRemove != null) {
      onRemove?.call(url);
    }
  }

  void _onRetry() {
    if (onRetry != null) {
      onRetry?.call(url);
    }
  }
}
