// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'webdav_cubit.dart';

abstract class WebDAVState extends Equatable {
  final List<SyncMedia> medias;
  final Exception? error;

  const WebDAVState({this.medias = const [], this.error});

  @override
  List<Object> get props => [medias];

}

class WebDAVInit extends WebDAVState {
  const WebDAVInit() : super();
}

class WebDAVValue extends WebDAVState {
  const WebDAVValue({super.medias});
}

class WebDAVFail extends WebDAVState {
  const WebDAVFail({super.error});
}

