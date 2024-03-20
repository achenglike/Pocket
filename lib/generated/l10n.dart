// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Pocket`
  String get appName {
    return Intl.message(
      'Pocket',
      name: 'appName',
      desc: '',
      args: [],
    );
  }

  /// `Tag Panel`
  String get menuTagPanel {
    return Intl.message(
      'Tag Panel',
      name: 'menuTagPanel',
      desc: '',
      args: [],
    );
  }

  /// `Spider Store`
  String get menuSpiderStore {
    return Intl.message(
      'Spider Store',
      name: 'menuSpiderStore',
      desc: '',
      args: [],
    );
  }

  /// `Pending Tasks`
  String get menuPendingTask {
    return Intl.message(
      'Pending Tasks',
      name: 'menuPendingTask',
      desc: '',
      args: [],
    );
  }

  /// `Nsfw Cover Blur`
  String get menuNsfwBlur {
    return Intl.message(
      'Nsfw Cover Blur',
      name: 'menuNsfwBlur',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV Sync`
  String get menuWebDAV {
    return Intl.message(
      'WebDAV Sync',
      name: 'menuWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `InApp Browser`
  String get menuBrowser {
    return Intl.message(
      'InApp Browser',
      name: 'menuBrowser',
      desc: '',
      args: [],
    );
  }

  /// `Clear Cookies`
  String get menuClearCookies {
    return Intl.message(
      'Clear Cookies',
      name: 'menuClearCookies',
      desc: '',
      args: [],
    );
  }

  /// `Task Log`
  String get menuTaskLog {
    return Intl.message(
      'Task Log',
      name: 'menuTaskLog',
      desc: '',
      args: [],
    );
  }

  /// `Developer Tool`
  String get menuDevTool {
    return Intl.message(
      'Developer Tool',
      name: 'menuDevTool',
      desc: '',
      args: [],
    );
  }

  /// `Menu showed Developer Tool`
  String get menuDevToolShow {
    return Intl.message(
      'Menu showed Developer Tool',
      name: 'menuDevToolShow',
      desc: '',
      args: [],
    );
  }

  /// `Menu hide Developer Tool`
  String get menuDevToolHide {
    return Intl.message(
      'Menu hide Developer Tool',
      name: 'menuDevToolHide',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get menuAbout {
    return Intl.message(
      'About',
      name: 'menuAbout',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get menuRetry {
    return Intl.message(
      'Retry',
      name: 'menuRetry',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get menuDelete {
    return Intl.message(
      'Delete',
      name: 'menuDelete',
      desc: '',
      args: [],
    );
  }

  /// `Cloud`
  String get menuDeleteCloud {
    return Intl.message(
      'Cloud',
      name: 'menuDeleteCloud',
      desc: '',
      args: [],
    );
  }

  /// `Local`
  String get menuDeleteLocal {
    return Intl.message(
      'Local',
      name: 'menuDeleteLocal',
      desc: '',
      args: [],
    );
  }

  /// `upload`
  String get menuUpload {
    return Intl.message(
      'upload',
      name: 'menuUpload',
      desc: '',
      args: [],
    );
  }

  /// `download`
  String get menuDownload {
    return Intl.message(
      'download',
      name: 'menuDownload',
      desc: '',
      args: [],
    );
  }

  /// `collect to task`
  String get toastAddToTask {
    return Intl.message(
      'collect to task',
      name: 'toastAddToTask',
      desc: '',
      args: [],
    );
  }

  /// `extract url fail`
  String get toastExtractFail {
    return Intl.message(
      'extract url fail',
      name: 'toastExtractFail',
      desc: '',
      args: [],
    );
  }

  /// `operate fail, pls retry`
  String get toastOperateFail {
    return Intl.message(
      'operate fail, pls retry',
      name: 'toastOperateFail',
      desc: '',
      args: [],
    );
  }

  /// `can not find cookie`
  String get toastNoCookie {
    return Intl.message(
      'can not find cookie',
      name: 'toastNoCookie',
      desc: '',
      args: [],
    );
  }

  /// `cookies copied to clipboard`
  String get toastCopyCookie {
    return Intl.message(
      'cookies copied to clipboard',
      name: 'toastCopyCookie',
      desc: '',
      args: [],
    );
  }

  /// `all cookies removed`
  String get toastCookieRemoved {
    return Intl.message(
      'all cookies removed',
      name: 'toastCookieRemoved',
      desc: '',
      args: [],
    );
  }

  /// `cookies remove error`
  String get toastCookieRemovedError {
    return Intl.message(
      'cookies remove error',
      name: 'toastCookieRemovedError',
      desc: '',
      args: [],
    );
  }

  /// `Url must start with http or https`
  String get toastUrlSchemeError {
    return Intl.message(
      'Url must start with http or https',
      name: 'toastUrlSchemeError',
      desc: '',
      args: [],
    );
  }

  /// `Url must not be empty`
  String get toastUrlEmpty {
    return Intl.message(
      'Url must not be empty',
      name: 'toastUrlEmpty',
      desc: '',
      args: [],
    );
  }

  /// `All Tags`
  String get titleAllTag {
    return Intl.message(
      'All Tags',
      name: 'titleAllTag',
      desc: '',
      args: [],
    );
  }

  /// `Spiders`
  String get titleSpiders {
    return Intl.message(
      'Spiders',
      name: 'titleSpiders',
      desc: '',
      args: [],
    );
  }

  /// `Pending Tasks`
  String get titleTasks {
    return Intl.message(
      'Pending Tasks',
      name: 'titleTasks',
      desc: '',
      args: [],
    );
  }

  /// `Log`
  String get titleLog {
    return Intl.message(
      'Log',
      name: 'titleLog',
      desc: '',
      args: [],
    );
  }

  /// `Parse Server`
  String get titleDevTool {
    return Intl.message(
      'Parse Server',
      name: 'titleDevTool',
      desc: '',
      args: [],
    );
  }

  /// `About Pocket`
  String get titleAbout {
    return Intl.message(
      'About Pocket',
      name: 'titleAbout',
      desc: '',
      args: [],
    );
  }

  /// `Version Update`
  String get titleUpdate {
    return Intl.message(
      'Version Update',
      name: 'titleUpdate',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV`
  String get titleWebDAV {
    return Intl.message(
      'WebDAV',
      name: 'titleWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `Subscribe`
  String get titlePurchase {
    return Intl.message(
      'Subscribe',
      name: 'titlePurchase',
      desc: '',
      args: [],
    );
  }

  /// `collect link from: {link}`
  String fmtCollectLink(Object link) {
    return Intl.message(
      'collect link from: $link',
      name: 'fmtCollectLink',
      desc: '',
      args: [link],
    );
  }

  /// `VERSION: {version}`
  String fmtVersion(Object version) {
    return Intl.message(
      'VERSION: $version',
      name: 'fmtVersion',
      desc: '',
      args: [version],
    );
  }

  /// `LICENSE: {license}`
  String fmtLicense(Object license) {
    return Intl.message(
      'LICENSE: $license',
      name: 'fmtLicense',
      desc: '',
      args: [license],
    );
  }

  /// `Delete task`
  String get taskDeleteTitle {
    return Intl.message(
      'Delete task',
      name: 'taskDeleteTitle',
      desc: '',
      args: [],
    );
  }

  /// `are you sure?`
  String get taskDeleteContent {
    return Intl.message(
      'are you sure?',
      name: 'taskDeleteContent',
      desc: '',
      args: [],
    );
  }

  /// `Set spider store url`
  String get spiderStoreUrl {
    return Intl.message(
      'Set spider store url',
      name: 'spiderStoreUrl',
      desc: '',
      args: [],
    );
  }

  /// `input url`
  String get spiderInputHint {
    return Intl.message(
      'input url',
      name: 'spiderInputHint',
      desc: '',
      args: [],
    );
  }

  /// `input url`
  String get hintInputUrl {
    return Intl.message(
      'input url',
      name: 'hintInputUrl',
      desc: '',
      args: [],
    );
  }

  /// `{size} new task added`
  String fmtNewMedia(Object size) {
    return Intl.message(
      '$size new task added',
      name: 'fmtNewMedia',
      desc: '',
      args: [size],
    );
  }

  /// `Pending Task Fail`
  String get pagePageStateFail {
    return Intl.message(
      'Pending Task Fail',
      name: 'pagePageStateFail',
      desc: '',
      args: [],
    );
  }

  /// `No pending task`
  String get pagePageStateEmpty {
    return Intl.message(
      'No pending task',
      name: 'pagePageStateEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Pending Task`
  String get taskStatePending {
    return Intl.message(
      'Pending Task',
      name: 'taskStatePending',
      desc: '',
      args: [],
    );
  }

  /// `Failed Task`
  String get taskStateFail {
    return Intl.message(
      'Failed Task',
      name: 'taskStateFail',
      desc: '',
      args: [],
    );
  }

  /// `Pending Url`
  String get urlStatePending {
    return Intl.message(
      'Pending Url',
      name: 'urlStatePending',
      desc: '',
      args: [],
    );
  }

  /// `Failed Url`
  String get urlStateFail {
    return Intl.message(
      'Failed Url',
      name: 'urlStateFail',
      desc: '',
      args: [],
    );
  }

  /// `No Data`
  String get pageStateEmpty {
    return Intl.message(
      'No Data',
      name: 'pageStateEmpty',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV Setting`
  String get webDAVSetTitle {
    return Intl.message(
      'WebDAV Setting',
      name: 'webDAVSetTitle',
      desc: '',
      args: [],
    );
  }

  /// `Url address`
  String get webDAVUrl {
    return Intl.message(
      'Url address',
      name: 'webDAVUrl',
      desc: '',
      args: [],
    );
  }

  /// `username`
  String get webDAVUsername {
    return Intl.message(
      'username',
      name: 'webDAVUsername',
      desc: '',
      args: [],
    );
  }

  /// `password`
  String get webDAVPassword {
    return Intl.message(
      'password',
      name: 'webDAVPassword',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV connect fail`
  String get webDAVConnectFail {
    return Intl.message(
      'WebDAV connect fail',
      name: 'webDAVConnectFail',
      desc: '',
      args: [],
    );
  }

  /// `Device time error, please check your device time`
  String get deviceTimeError {
    return Intl.message(
      'Device time error, please check your device time',
      name: 'deviceTimeError',
      desc: '',
      args: [],
    );
  }

  /// `Pay Success`
  String get paySuccess {
    return Intl.message(
      'Pay Success',
      name: 'paySuccess',
      desc: '',
      args: [],
    );
  }

  /// `{time} subscribe for {num}{unit}`
  String payDescFmt(Object time, Object num, Object unit) {
    return Intl.message(
      '$time subscribe for $num$unit',
      name: 'payDescFmt',
      desc: '',
      args: [time, num, unit],
    );
  }

  /// `Day`
  String get timeDay {
    return Intl.message(
      'Day',
      name: 'timeDay',
      desc: '',
      args: [],
    );
  }

  /// `Month`
  String get timeMonth {
    return Intl.message(
      'Month',
      name: 'timeMonth',
      desc: '',
      args: [],
    );
  }

  /// `Year`
  String get timeYear {
    return Intl.message(
      'Year',
      name: 'timeYear',
      desc: '',
      args: [],
    );
  }

  /// `Week`
  String get timeWeek {
    return Intl.message(
      'Week',
      name: 'timeWeek',
      desc: '',
      args: [],
    );
  }

  /// `spider node init fail`
  String get spiderInitFail {
    return Intl.message(
      'spider node init fail',
      name: 'spiderInitFail',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'zh'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
