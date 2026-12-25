// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/utils/logger.dart';

Future<T> retry<T>(Future<T> Function() codeBlock,
    {int maxAttempts = 3}) async {
  int attempt = 0;

  while (true) {
    try {
      return await codeBlock();
    } catch (error) {
      logger.e("Attempt $attempt failed: $error");
      attempt++;
      if (attempt >= maxAttempts) {
        rethrow;
      }
      await Future.delayed(const Duration(seconds: 1));
    }
  }
}