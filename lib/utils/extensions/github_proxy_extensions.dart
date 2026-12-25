// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:pocket/utils/logger.dart';

import '../constants/strings.dart';

bool? flag;

Future<bool> isGithubBlocked() async {
  try {
    final response = await Dio().get(appConfig,
        options: Options(sendTimeout: const Duration(seconds: 5), receiveTimeout:  const Duration(seconds: 5)));
    logger.d("get github.com response status: ${response.statusCode}");
    if (response.statusCode == HttpStatus.ok) {
      return false;
    } else {
      return true;
    }
  } catch (e) {
    logger.d(e);
    return true;
  }
}

Future<bool> blocked() async {
  flag ??= await isGithubBlocked();
  return flag!;
}

final _githubReg =
    RegExp(r'^(https?://)?(www\.)?(github\.com|raw\.githubusercontent\.com)');

extension GithubProxy on String {
  // if in China use proxy
  Future<String> proxy() async {
    return (_githubReg.hasMatch(this) && await blocked())
        ? "https://mirror.ghproxy.com/$this"
        : this;
  }
}
