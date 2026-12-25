// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';

import '../../utils/constants/color.dart';

class SettingItemWidget extends HookWidget {
  final String title;
  final Function? onTap;

  const SettingItemWidget(this.title, {this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    // 一行布局，左侧名称，右侧箭头显示，垂直居中, 左右间距16，上下间距12, 高度48
    return GestureDetector(
      onTap: () => onTap?.call(),
      behavior: HitTestBehavior.translucent,
      child: Container(
        height: 48,
        padding: const EdgeInsetsDirectional.only(
            start: 16, top: 10, end: 16, bottom: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Butler',
                fontWeight: FontWeight.w500,
                fontSize: 15,
                color: grayOne,
              ),
            ),
            const Icon(Ionicons.chevron_forward_outline, size: 15, color: grayThree),
          ],
        ),
      ),
    );
  }
}
