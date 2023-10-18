// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:fluro/fluro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:pocket/config/application.dart';
import 'package:pocket/generated/l10n.dart';

import '../cubits/tag/tags_cubit.dart';

class TagsView extends HookWidget {
  const TagsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TagsCubit, TagsState>(
      builder: (_, state) {
        return SizedBox(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 16.0),
                  child: Text(
                    S.of(context).titleAllTag,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                // horizontal scroll view of selected tags, tag to tag has 10 space or padding

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Wrap(
                    spacing: 10.0,
                    runSpacing: 10.0,
                    children: <Widget>[
                      ...state.tags.map((tag) => ActionChip(
                            label: Text(tag.name),
                            onPressed: () {
                              Navigator.of(context).pop(true);
                              Application.router.navigateTo(
                                  context, "/tagtasks/${tag.name}",
                                  transition: TransitionType.inFromRight);
                            },
                          ))
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
