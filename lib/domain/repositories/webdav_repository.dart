// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.



abstract class WebDAVRepository {
  Future<void> connect(String url, String user, String password);

  Future<void> disconnect();
}
