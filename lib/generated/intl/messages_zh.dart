// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh locale. All the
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
  String get localeName => 'zh';

  static String m0(link) => "从以下内容提取链接: ${link}";

  static String m1(license) => "开源协议: ${license}";

  static String m2(size) => "${size}条新内容";

  static String m3(version) => "版本: ${version}";

  static String m4(time, num, unit) => "${time}订阅了${num}${unit}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
        "deviceTimeError":
            MessageLookupByLibrary.simpleMessage("当前设备时间错误，请检查设备时间"),
        "fmtCollectLink": m0,
        "fmtLicense": m1,
        "fmtNewMedia": m2,
        "fmtVersion": m3,
        "hintInputUrl": MessageLookupByLibrary.simpleMessage("输入 url"),
        "menuAbout": MessageLookupByLibrary.simpleMessage("关于"),
        "menuBrowser": MessageLookupByLibrary.simpleMessage("浏览器"),
        "menuClearCookies": MessageLookupByLibrary.simpleMessage("清除Cookies"),
        "menuDelete": MessageLookupByLibrary.simpleMessage("删除"),
        "menuDeleteCloud": MessageLookupByLibrary.simpleMessage("云端"),
        "menuDeleteLocal": MessageLookupByLibrary.simpleMessage("本地"),
        "menuDevTool": MessageLookupByLibrary.simpleMessage("开发工具"),
        "menuDevToolHide": MessageLookupByLibrary.simpleMessage("菜单中隐藏了开发工具"),
        "menuDevToolShow": MessageLookupByLibrary.simpleMessage("菜单中显示了开发工具"),
        "menuDownload": MessageLookupByLibrary.simpleMessage("下载"),
        "menuNsfwBlur": MessageLookupByLibrary.simpleMessage("模糊NSFW封面"),
        "menuPendingTask": MessageLookupByLibrary.simpleMessage("当前任务"),
        "menuRetry": MessageLookupByLibrary.simpleMessage("重试"),
        "menuSpiderStore": MessageLookupByLibrary.simpleMessage("爬虫商店"),
        "menuTagPanel": MessageLookupByLibrary.simpleMessage("全部标签"),
        "menuTaskLog": MessageLookupByLibrary.simpleMessage("日志"),
        "menuUpload": MessageLookupByLibrary.simpleMessage("上传"),
        "menuWebDAV": MessageLookupByLibrary.simpleMessage("WebDAV同步"),
        "pagePageStateEmpty": MessageLookupByLibrary.simpleMessage("没有需要处理的任务"),
        "pagePageStateFail": MessageLookupByLibrary.simpleMessage("获取处理中任务失败"),
        "pageStateEmpty": MessageLookupByLibrary.simpleMessage("没有内容"),
        "payDescFmt": m4,
        "paySuccess": MessageLookupByLibrary.simpleMessage("支付成功"),
        "spiderInitFail": MessageLookupByLibrary.simpleMessage("爬虫加载失败"),
        "spiderInputHint": MessageLookupByLibrary.simpleMessage("输入url"),
        "spiderStoreUrl": MessageLookupByLibrary.simpleMessage("设置爬虫商店url"),
        "taskDeleteContent": MessageLookupByLibrary.simpleMessage("确定删除?"),
        "taskDeleteTitle": MessageLookupByLibrary.simpleMessage("删除内容"),
        "taskStateFail": MessageLookupByLibrary.simpleMessage("失败的任务"),
        "taskStatePending": MessageLookupByLibrary.simpleMessage("待执行任务"),
        "timeDay": MessageLookupByLibrary.simpleMessage("天"),
        "timeMonth": MessageLookupByLibrary.simpleMessage("月"),
        "timeWeek": MessageLookupByLibrary.simpleMessage("周"),
        "timeYear": MessageLookupByLibrary.simpleMessage("年"),
        "titleAbout": MessageLookupByLibrary.simpleMessage("关于Pocket"),
        "titleAllTag": MessageLookupByLibrary.simpleMessage("全部标签"),
        "titleDevTool": MessageLookupByLibrary.simpleMessage("解析服务"),
        "titleLog": MessageLookupByLibrary.simpleMessage("日志"),
        "titlePurchase": MessageLookupByLibrary.simpleMessage("订阅"),
        "titleSpiders": MessageLookupByLibrary.simpleMessage("爬虫"),
        "titleTasks": MessageLookupByLibrary.simpleMessage("当前任务"),
        "titleUpdate": MessageLookupByLibrary.simpleMessage("版本更新"),
        "titleWebDAV": MessageLookupByLibrary.simpleMessage("WebDAV"),
        "toastAddToTask": MessageLookupByLibrary.simpleMessage("添加到任务"),
        "toastCookieRemoved": MessageLookupByLibrary.simpleMessage("清除完成"),
        "toastCookieRemovedError": MessageLookupByLibrary.simpleMessage("清除出错"),
        "toastCopyCookie": MessageLookupByLibrary.simpleMessage("Cookies拷贝成功"),
        "toastExtractFail": MessageLookupByLibrary.simpleMessage("提取链接失败"),
        "toastNoCookie": MessageLookupByLibrary.simpleMessage("没找到Cookie"),
        "toastOperateFail": MessageLookupByLibrary.simpleMessage("操作失败，请重试"),
        "toastUrlEmpty": MessageLookupByLibrary.simpleMessage("链接不能为空"),
        "toastUrlSchemeError":
            MessageLookupByLibrary.simpleMessage("链接没有http/https协议头"),
        "urlStateFail": MessageLookupByLibrary.simpleMessage("失败的Url"),
        "urlStatePending": MessageLookupByLibrary.simpleMessage("待解析Url"),
        "webDAVConnectFail": MessageLookupByLibrary.simpleMessage("WebDAV连接失败"),
        "webDAVPassword": MessageLookupByLibrary.simpleMessage("密码"),
        "webDAVSetTitle": MessageLookupByLibrary.simpleMessage("设置WebDAV"),
        "webDAVUrl": MessageLookupByLibrary.simpleMessage("服务器地址"),
        "webDAVUsername": MessageLookupByLibrary.simpleMessage("用户名")
      };
}
