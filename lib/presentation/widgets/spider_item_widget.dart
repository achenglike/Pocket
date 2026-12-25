// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/views/spiders_view.dart';
import 'package:pocket/utils/logger.dart';
import 'package:shimmer/shimmer.dart';

class SpiderItemWidget extends HookWidget {
  final SpiderScript script;
  final SpiderStatus status;
  final Future<void> Function(SpiderScript script)? onDelete;
  final Future<void> Function(SpiderScript script)? onUpdate;
  final Future<void> Function(SpiderScript script)? onInstall;

  const SpiderItemWidget(
      {Key? key,
      required this.script,
      required this.status,
      required this.onDelete,
      required this.onUpdate,
      required this.onInstall})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shadowColor: Colors.transparent,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    script.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    script.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Container(
              child: OperateButton(
                _getIconForStatus(),
                () async {
                  await _performOperation();
                },
              ),
              padding: const EdgeInsets.only(left: 16, right: 8),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForStatus() {
    switch (status) {
      case SpiderStatus.same:
        return Icons.delete_forever_rounded;
      case SpiderStatus.uninstall:
        return Icons.install_mobile_rounded;
      case SpiderStatus.needUpdate:
        return Icons.update_rounded;
      default:
        return Icons.error_rounded;
    }
  }

  Future<void> _performOperation() async {
    switch (status) {
      case SpiderStatus.same:
        await onDelete?.call(script);
        break;
      case SpiderStatus.uninstall:
        await onInstall?.call(script);
        break;
      case SpiderStatus.needUpdate:
        await onUpdate?.call(script);
        break;
      default:
        break;
    }
  }
}

class OperateButton extends HookWidget {
  final IconData icon;
  final Future<void> Function() tap;

  const OperateButton(this.icon, this.tap, {super.key});

  @override
  Widget build(BuildContext context) {
    final operating = useState(false);
    return GestureDetector(
      onTap: () async {
        if (operating.value) return;
        operating.value = true;
        try {
          await tap.call();
        } catch (e) {
          logger.e(e);
          showToast(S.of(context).toastOperateFail);
        } finally {
          operating.value = false;
        }
      },
      child: _iconWidget(!operating.value),
    );
  }

  Widget _iconWidget(bool normal) {
    if (normal) {
      return Icon(
        icon,
        size: 24,
      );
    } else {
      return Shimmer.fromColors(
        baseColor: Colors.grey,
        highlightColor: Colors.black,
        child: Icon(
          icon,
          size: 24,
        ),
      );
    }
  }
}
