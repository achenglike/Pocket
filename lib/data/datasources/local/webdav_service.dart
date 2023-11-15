// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:webdav_client/webdav_client.dart';

class WebDAVService {
  Client? client;
  Future<void> connect(String url, String user, String password) async {
    var client = newClient(url, user: user, password: password, debug: true);
    await client.ping();
    this.client = client;
  }

  Future<void> disconnect() async {
    client = null;
  }
}
