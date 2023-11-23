// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:encrypt/encrypt.dart';
import 'package:equatable/equatable.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pocket/domain/models/cloud_sync_model.dart';
import 'package:pocket/domain/repositories/sync_cloud_repository.dart';
import 'package:pocket/utils/logger.dart';

part 'webdav_state.dart';

class WebDAVCubit extends Cubit<WebDAVState> {
  final SyncCloudRepository _webDAVRepository;

  WebDAVCubit(this._webDAVRepository) : super(const WebDAVInit()) {
    _webDAVRepository.syncMedias().listen((event) {
      emit(WebDAVValue(medias: event));
    });
  }

  Future<bool> autoConnect() => connect(WebDAVHelper.getUrl(),
      WebDAVHelper.getUser(), WebDAVHelper.getPassword());

  Future<bool> connect(String url, String user, String password) async {
    emit(const WebDAVInit());
    try {
      await _webDAVRepository.connect(url, user, password);
      // emit(WebDAVConnected());
      return true;
    } catch (e) {
      logger.e(e);
      emit(WebDAVFail(error: Exception(e)));
      return false;
    }
  }

  Future<void> syncToCloud(SyncMedia media) {
    return _webDAVRepository.syncToCloud(media);
  }

  Future<void> syncAllToCloud() {
    // find all local only call syncToCloud
    var localOnly =
        state.medias.where((element) => element.state == syncStateLocal);
    return Future.wait(
        localOnly.map((element) => _webDAVRepository.syncToCloud(element)));
  }

  Future<void> logoutWebDav() async {
    await WebDAVHelper.setAutoConnect(false);
    return _webDAVRepository.disconnect();
  }

  Future<void> removeCloud(SyncMedia media) {
    return _webDAVRepository.removeCloud(media);
  }

  Future<void> downFromCloud(SyncMedia media) {
    return _webDAVRepository.downFromCloud(media);
  }

  Future<void> downAllFromCloud() {
    // find all cloud only call downFromCloud
    var localOnly =
        state.medias.where((element) => element.state == syncStateCloud);
    return Future.wait(
        localOnly.map((element) => _webDAVRepository.downFromCloud(element)));
  }
}

class WebDAVHelper {
  static const String _webDAVUrl = "_webdav_url";
  static const String _webDAVUser = "_webdav_user";
  static const String _webDAVPassword = "_webdav_password";
  static const String _webDAVAutoConnect = "_webdav_auto_connect";

  static final _iv = IV.fromSecureRandom(16);
  static final _encrypter = Encrypter(AES(Key.fromUtf8('ypeHy4gqdh63QhES')));

  static Future<void> saveUserinfo(
      String url, String user, String password) async {
    await GetStorage().write(_webDAVUrl, url);
    await GetStorage().write(_webDAVUser, user);

    final encrypted = _encrypter.encrypt(password, iv: _iv);
    await GetStorage()
        .write(_webDAVPassword, base64.encode(_iv.bytes) + encrypted.base64);

    await GetStorage().write(_webDAVAutoConnect, true);
  }

  static bool isStoredUserInfo() {
    return GetStorage().hasData(_webDAVUrl) &&
        GetStorage().hasData(_webDAVUser) &&
        GetStorage().hasData(_webDAVPassword);
  }

  static Future<void> setAutoConnect(bool autoConnect) async {
    await GetStorage().write(_webDAVAutoConnect, autoConnect);
  }

  static bool isAutoConnect() {
    return GetStorage().read(_webDAVAutoConnect) ?? false;
  }

  static String getUrl() {
    return GetStorage().read(_webDAVUrl) ?? '';
  }

  static String getUser() {
    return GetStorage().read(_webDAVUser) ?? '';
  }

  static String getPassword() {
    var encrypted = GetStorage().read(_webDAVPassword);
    if (encrypted != null) {
      try {
        final ivLength = base64.encode(_iv.bytes).length;
        final extractedIV = IV(Uint8List.fromList(base64.decode(encrypted.substring(0, ivLength))));
        final encryptedText = encrypted.substring(ivLength);
        return _encrypter.decrypt64(encryptedText, iv: extractedIV);
      } catch (e) {
        logger.e(e);
        return '';
      }
    } else {
      return '';
    }
  }
}
