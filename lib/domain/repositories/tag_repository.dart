// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/domain/models/task_model.dart';


abstract class TagRepository {
  Stream<List<Tag>> allTag();

  Future<void> addTag(Tag tag);

  Future<void> deleteTag(Tag tag);

  Future<void> taskUpdateTags(Task task, List<Tag> tags);

  Future<List<Tag>> taskTags(Task task);
}
