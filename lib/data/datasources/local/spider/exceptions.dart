// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

class SpiderException implements Exception {
  final String message;

  SpiderException(this.message);

  @override
  String toString() => "message:$message";
}
