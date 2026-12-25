// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'url_content_cubit.dart';

abstract class UrlContentState extends Equatable {
  final String content;
  final Exception? error;

  const UrlContentState({this.content = '', this.error});

  @override
  List<Object> get props => [];
}

class UrlContentInit extends UrlContentState {}

class UrlContentValue extends UrlContentState {
  const UrlContentValue({super.content});
}

class UrlContentFail extends UrlContentState {
  const UrlContentFail({super.error});
}
