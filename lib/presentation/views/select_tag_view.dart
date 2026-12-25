// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/string.dart';

import '../cubits/tag/tags_cubit.dart';

class SelectTagView extends HookWidget {
  final Task task;
  final List<Tag> tags;

  const SelectTagView(this.task, this.tags, {super.key});

  @override
  Widget build(BuildContext context) {
    var selectedTags = useState(<Tag>[]);
    useEffect(() {
      BlocProvider.of<TagsCubit>(context)
          .taskTags(task)
          .then((value) => selectedTags.value = value);

      changed() {
        tags.clear();
        tags.addAll(selectedTags.value);
      }
      selectedTags.addListener(changed);
      return () {
        selectedTags.removeListener(changed);
      };
    }, [task]);
    var textEditingController = useTextEditingController();
    return BlocBuilder<TagsCubit, TagsState>(
      builder: (_, state) {
        return SizedBox(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 16.0),
                  child: Text(
                    "Selected Tag",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                // horizontal scroll view of selected tags, tag to tag has 10 space or padding
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 16,
                      ),
                      ...selectedTags.value.map((e) => Padding(
                            padding: const EdgeInsets.only(right: 10.0),
                            child: InputChip(
                              label: Text(e.name),
                              selected: false,
                              onDeleted: () {
                                selectedTags.value = [...(selectedTags.value..remove(e))];
                              },
                            ),
                          )),
                      ActionChip(
                        label: ConstrainedBox(
                          constraints:
                              const BoxConstraints(minWidth: 48, maxHeight: 20),
                          child: IntrinsicWidth(
                            child: TextField(
                              controller: textEditingController,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                  hintText: "New Tag",
                                  contentPadding: EdgeInsets.only(bottom: 10)),
                              style: Theme.of(context).textTheme.bodyMedium,
                              onSubmitted: (value) {
                                selectedTags.value = [...selectedTags.value, Tag(fastHash(value), value)];
                                textEditingController.clear();
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 16,
                      ),
                    ],
                  ),
                ),

                const Divider(
                  indent: 16,
                  endIndent: 16,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Wrap(
                    spacing: 10.0,
                    runSpacing: 10.0,
                    children: <Widget>[
                      ...state.tags.map((tag) => FilterChip(
                            label: Text(tag.name),
                            onSelected: (selected) {
                              if (selected) {
                                selectedTags.value = [...selectedTags.value, tag];
                              }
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
