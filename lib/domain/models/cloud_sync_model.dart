// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:equatable/equatable.dart';

const int syncStateSync = 0;
const int syncStateCloud = 1;
const int syncStateLocal = 2;

class SyncMedia with EquatableMixin {
  String mediaId;
  String mediaName;
  String? mediaCover;
  int createTime;
  int state;

  SyncMedia(this.mediaId, this.mediaName, this.mediaCover, this.createTime,
      this.state);

  @override
  List<Object?> get props =>
      [mediaId, mediaName, mediaCover, createTime, state];
}
