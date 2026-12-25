// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

class NetErrorException implements Exception {
  String message;
  dynamic data;
  NetErrorException({this.message = 'net error', this.data});
}

class DataErrorException implements Exception {
  String message;
  dynamic data;
  DataErrorException({this.message = 'data parse error', this.data});
}
