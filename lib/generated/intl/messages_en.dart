// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(link) => "collect link from: ${link}";

  static String m1(license) => "LICENSE: ${license}";

  static String m2(size) => "${size} new task added";

  static String m3(version) => "VERSION: ${version}";

  static String m4(time, num, unit) => "${time} subscribe for ${num}${unit}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "appName": MessageLookupByLibrary.simpleMessage("Pocket"),
        "deviceTimeError": MessageLookupByLibrary.simpleMessage(
            "Device time error, please check your device time"),
        "fmtCollectLink": m0,
        "fmtLicense": m1,
        "fmtNewMedia": m2,
        "fmtVersion": m3,
        "hintInputUrl": MessageLookupByLibrary.simpleMessage("input url"),
        "menuAbout": MessageLookupByLibrary.simpleMessage("About"),
        "menuBrowser": MessageLookupByLibrary.simpleMessage("InApp Browser"),
        "menuClearCookies":
            MessageLookupByLibrary.simpleMessage("Clear Cookies"),
        "menuDelete": MessageLookupByLibrary.simpleMessage("Delete"),
        "menuDeleteCloud": MessageLookupByLibrary.simpleMessage("Cloud"),
        "menuDeleteLocal": MessageLookupByLibrary.simpleMessage("Local"),
        "menuDevTool": MessageLookupByLibrary.simpleMessage("Developer Tool"),
        "menuDevToolHide":
            MessageLookupByLibrary.simpleMessage("Menu hide Developer Tool"),
        "menuDevToolShow":
            MessageLookupByLibrary.simpleMessage("Menu showed Developer Tool"),
        "menuDownload": MessageLookupByLibrary.simpleMessage("download"),
        "menuNsfwBlur": MessageLookupByLibrary.simpleMessage("Nsfw Cover Blur"),
        "menuPendingTask":
            MessageLookupByLibrary.simpleMessage("Pending Tasks"),
        "menuRetry": MessageLookupByLibrary.simpleMessage("Retry"),
        "menuSpiderStore": MessageLookupByLibrary.simpleMessage("Spider Store"),
        "menuTagPanel": MessageLookupByLibrary.simpleMessage("Tag Panel"),
        "menuTaskLog": MessageLookupByLibrary.simpleMessage("Task Log"),
        "menuUpload": MessageLookupByLibrary.simpleMessage("upload"),
        "menuWebDAV": MessageLookupByLibrary.simpleMessage("WebDAV Sync"),
        "pagePageStateEmpty":
            MessageLookupByLibrary.simpleMessage("No pending task"),
        "pagePageStateFail":
            MessageLookupByLibrary.simpleMessage("Pending Task Fail"),
        "pageStateEmpty": MessageLookupByLibrary.simpleMessage("No Data"),
        "payDescFmt": m4,
        "paySuccess": MessageLookupByLibrary.simpleMessage("Pay Success"),
        "spiderInitFail":
            MessageLookupByLibrary.simpleMessage("spider node init fail"),
        "spiderInputHint": MessageLookupByLibrary.simpleMessage("input url"),
        "spiderStoreUrl":
            MessageLookupByLibrary.simpleMessage("Set spider store url"),
        "taskDeleteContent":
            MessageLookupByLibrary.simpleMessage("are you sure?"),
        "taskDeleteTitle": MessageLookupByLibrary.simpleMessage("Delete task"),
        "taskStateFail": MessageLookupByLibrary.simpleMessage("Failed Task"),
        "taskStatePending":
            MessageLookupByLibrary.simpleMessage("Pending Task"),
        "timeDay": MessageLookupByLibrary.simpleMessage("Day"),
        "timeMonth": MessageLookupByLibrary.simpleMessage("Month"),
        "timeWeek": MessageLookupByLibrary.simpleMessage("Week"),
        "timeYear": MessageLookupByLibrary.simpleMessage("Year"),
        "titleAbout": MessageLookupByLibrary.simpleMessage("About Pocket"),
        "titleAllTag": MessageLookupByLibrary.simpleMessage("All Tags"),
        "titleDevTool": MessageLookupByLibrary.simpleMessage("Parse Server"),
        "titleLog": MessageLookupByLibrary.simpleMessage("Log"),
        "titlePurchase": MessageLookupByLibrary.simpleMessage("Subscribe"),
        "titleSpiders": MessageLookupByLibrary.simpleMessage("Spiders"),
        "titleTasks": MessageLookupByLibrary.simpleMessage("Pending Tasks"),
        "titleUpdate": MessageLookupByLibrary.simpleMessage("Version Update"),
        "titleWebDAV": MessageLookupByLibrary.simpleMessage("WebDAV"),
        "toastAddToTask":
            MessageLookupByLibrary.simpleMessage("collect to task"),
        "toastCookieRemoved":
            MessageLookupByLibrary.simpleMessage("all cookies removed"),
        "toastCookieRemovedError":
            MessageLookupByLibrary.simpleMessage("cookies remove error"),
        "toastCopyCookie":
            MessageLookupByLibrary.simpleMessage("cookies copied to clipboard"),
        "toastExtractFail":
            MessageLookupByLibrary.simpleMessage("extract url fail"),
        "toastNoCookie":
            MessageLookupByLibrary.simpleMessage("can not find cookie"),
        "toastOperateFail":
            MessageLookupByLibrary.simpleMessage("operate fail, pls retry"),
        "toastUrlEmpty":
            MessageLookupByLibrary.simpleMessage("Url must not be empty"),
        "toastUrlSchemeError": MessageLookupByLibrary.simpleMessage(
            "Url must start with http or https"),
        "urlStateFail": MessageLookupByLibrary.simpleMessage("Failed Url"),
        "urlStatePending": MessageLookupByLibrary.simpleMessage("Pending Url"),
        "webDAVConnectFail":
            MessageLookupByLibrary.simpleMessage("WebDAV connect fail"),
        "webDAVPassword": MessageLookupByLibrary.simpleMessage("password"),
        "webDAVSetTitle":
            MessageLookupByLibrary.simpleMessage("WebDAV Setting"),
        "webDAVUrl": MessageLookupByLibrary.simpleMessage("Url address"),
        "webDAVUsername": MessageLookupByLibrary.simpleMessage("username")
      };
}
