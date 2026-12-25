// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'log_cubit.dart';

abstract class LogState extends Equatable {
  final List<String> lines;

  const LogState(this.lines);

  @override
  List<Object> get props => [lines];
}

class LogInitial extends LogState {
  LogInitial() : super([]);
}

class LogValue extends LogState {
  const LogValue(super.lines);
}
