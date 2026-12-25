// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'pre_url_cubit.dart';

abstract class PreUrlState extends Equatable {
  final List<String> pending;
  final List<String> fail;

  const PreUrlState({this.pending = const [], this.fail = const []});

  @override
  List<Object> get props => [pending, fail];
}

class PreUrlInit extends PreUrlState {
  const PreUrlInit();
}

class PreUrlValue extends PreUrlState {
  const PreUrlValue({super.pending, super.fail});
}
