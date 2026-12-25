// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

Future<String> deviceId() async {
  File file = File((await getApplicationSupportDirectory()).path +
      Platform.pathSeparator +
      "_deviceId");
  if (!file.existsSync()) {
    file.createSync();
    var deviceId = const Uuid().v4();
    file.writeAsString(deviceId);
  }
  return file.readAsStringSync();
}
