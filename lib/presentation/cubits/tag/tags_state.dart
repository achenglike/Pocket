// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'tags_cubit.dart';

abstract class TagsState extends Equatable {
  final List<Tag> tags;
  final Exception? error;

  const TagsState({this.tags = const [], this.error});

  @override
  List<Object> get props => [tags];
}

class TagsInit extends TagsState {
  const TagsInit() : super();
}

class TagsValue extends TagsState {
  const TagsValue({super.tags});
}

class TagsFail extends TagsState {
  const TagsFail({super.error});
}