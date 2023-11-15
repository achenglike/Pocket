// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:pocket/data/datasources/local/webdav_service.dart';
import 'package:pocket/domain/repositories/webdav_repository.dart';

class WebDAVRepositoryImpl extends WebDAVRepository {
  final WebDAVService _davService;

  WebDAVRepositoryImpl(this._davService);

  @override
  Future<void> connect(String url, String user, String password) {
    return _davService.connect(url, user, password);
  }

  @override
  Future<void> disconnect() {
    return _davService.disconnect();
  }
}
