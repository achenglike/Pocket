// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'devtool_cubit.dart';

class DevtoolState extends Equatable {
  final bool show;

  const DevtoolState(this.show);

  @override
  List<Object> get props => [show];
}
