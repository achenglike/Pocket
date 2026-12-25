// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'clipboard_cubit.dart';

abstract class ClipboardState extends Equatable {
  const ClipboardState();
}

class ClipboardInitial extends ClipboardState {
  @override
  List<Object> get props => [];
}

class ClipboardValue extends ClipboardState {
  final String info;
  final String url;

  const ClipboardValue(this.info, this.url);

  @override
  List<Object> get props => [info, url];
}
