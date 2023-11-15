import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pocket/domain/repositories/webdav_repository.dart';
import 'package:pocket/utils/logger.dart';

part 'webdav_state.dart';

class WebDAVCubit extends Cubit<WebDAVState> {
  final WebDAVRepository _webDAVRepository;

  WebDAVCubit(this._webDAVRepository) : super(const WebDAVInit());

  Future<bool> autoConnect() => connect(WebDAVHelper.getUrl(), WebDAVHelper.getUser(), WebDAVHelper.getPassword());

  Future<bool> connect(String url, String user, String password) async {
    // emit(WebDAVConnecting());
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
}

class WebDAVHelper {
  static const String _webDAVUrl = "_webdav_url";
  static const String _webDAVUser = "_webdav_user";
  static const String _webDAVPassword = "_webdav_password";

  static Future<void> saveUserinfo(String url, String user, String password) async {
    await GetStorage().write(_webDAVUrl, url);
    await GetStorage().write(_webDAVUser, user);
    await GetStorage().write(_webDAVPassword, password);
  }

  static bool isStoredUserInfo() {
    return GetStorage().hasData(_webDAVUrl) &&
        GetStorage().hasData(_webDAVUser) &&
        GetStorage().hasData(_webDAVPassword);
  }

  static String getUrl() {
    return GetStorage().read(_webDAVUrl) ?? '';
  }

  static String getUser() {
    return GetStorage().read(_webDAVUser) ?? '';
  }

  static String getPassword() {
    return GetStorage().read(_webDAVPassword) ?? '';
  }
}