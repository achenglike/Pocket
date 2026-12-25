// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';

class RememberStreamController<T> {
  final StreamController<T> streamController = StreamController();
  T? _lastValue;

  add(T event) {
    _lastValue = event;
    streamController.add(event);
  }

  T? get lastValue => _lastValue;

  Stream<T> get stream => streamController.stream;
}
