// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'nsfw_blur_cubit.dart';

class NsfwBlurState extends Equatable {
  final double blur;

  NsfwBlurState(this.blur);

  @override
  List<Object> get props => [blur];
}
