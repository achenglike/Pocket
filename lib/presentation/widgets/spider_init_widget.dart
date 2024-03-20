// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/spider/spiders_init_cubit.dart';


class SpiderInitWidget extends HookWidget {
  final Widget child;

  const SpiderInitWidget(this.child, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SpidersInitCubit, SpidersInitState>(
      builder: (_, initState) {
        if (initState is SpidersInitInitial) {
          return Container(
            constraints: const BoxConstraints.expand(),
            color: Colors.white,
            child: const Center(
              child: CupertinoActivityIndicator(),
            ),
          );
        } else {
          if (initState is SpidersInitFail) {
            showToast(S.of(context).spiderInitFail);
          }
          return child;
        }
      },
    );
  }
}
