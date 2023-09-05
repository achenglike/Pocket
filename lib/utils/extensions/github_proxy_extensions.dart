import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:pocket/utils/logger.dart';

import '../constants/strings.dart';

bool? flag;

Future<bool> isGithubBlocked() async {
  try {
    final response = await Dio().get(appConfig,
        options: Options(sendTimeout: 5000, receiveTimeout: 5000));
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
        ? "https://ghproxy.com/$this"
        : this;
  }
}
