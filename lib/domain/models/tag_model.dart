// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';

class Tag with EquatableMixin{
  int id;
  String name;

  Tag(this.id, this.name);

  @override
  List<Object?> get props => [id, name];
}
