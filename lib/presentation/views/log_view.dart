// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/tool/log_cubit.dart';
import 'package:pocket/utils/logger.dart';

class LogView extends HookWidget {
  const LogView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).titleLog),
      ),
      body: BlocBuilder<LogCubit, LogState>(
        builder: (_, state) {
          if (state is LogInitial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is LogValue) {
            if (state.lines.isEmpty) {
              return Center(
                child: Text(S.of(context).pageStateEmpty),
              );
            } else {
              return ListView.builder(
                itemCount: state.lines.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 2, horizontal: 16),
                    child: Text(
                      state.lines[index],
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                },
              );
            }
          } else {
            return const Center(
              child: Text('read log fail'),
            );
          }
        },
      ),
    );
  }
}
