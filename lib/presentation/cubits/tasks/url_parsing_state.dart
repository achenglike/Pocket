// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'url_parsing_cubit.dart';

@immutable
abstract class UrlParsingState extends Equatable {
  final String? url;

  const UrlParsingState({this.url});

  @override
  List<Object?> get props => [];
}

class UrlParsingNow extends UrlParsingState {
  const UrlParsingNow(String url) : super(url: url);
}

class UrlParsingNone extends UrlParsingState {
  const UrlParsingNone() : super(url: null);
}
