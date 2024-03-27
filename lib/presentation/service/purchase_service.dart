import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_iap_verificator/flutter_iap_verificator.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/utils/extensions/remeber_stream_controller.dart';
import 'package:pocket/utils/functions.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/purchase/platform_ios_channel.dart';

class PurchaseService {
  final Set<String> _kIds = <String>{'com.imooc.testflutter.product2'};
  final RememberStreamController<bool> _inServicingPeriod = RememberStreamController();
  final String _orderKey = "orderInfo";
  final _secureStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
      ));


  void init() {
    _loadOrder();
    IOSPurchaseHelper.purchaseSuccessChannel.setMessageHandler((dynamic message) async {
      // 处理购买成功的逻辑
      //  ["receipt":receipt, "date": date, "pid": pid, "type": type]
      //  string                double      string        int
      var verification = _LocalPurchaseVerification(verificationData: message['receipt'], productId: message['pid'], purchaseTime: (message['date'] as double).round());

      _processTransaction(verification, message['type'] == 1);
      return '';
    });
    IOSPurchaseHelper.purchaseFailChannel.setMessageHandler((dynamic message) async {
      // 处理购买失败的逻辑
      logger.e(message);
      _buying.completeError("message");
      return '';
    });
  }

  // is in service period
  bool inServicing() {
    return _inServicingPeriod.lastValue == true || !Platform.isIOS;
  }

  Completer<bool> _buying = Completer();
  Future<bool> orderProduct(String productId) {
    if (_buying.isCompleted) {
      _buying = Completer();
    }
    // 设置30s超时异常,先设置个300s超时，这个地方的逻辑后面再处理
    Future<bool> future = _buying.future.timeout(const Duration(seconds: 300), onTimeout: () {
      return Future.error('Operation timed out');
    });

    IOSPurchaseHelper.startPurchase(productId);
    return future;
  }

  void _loadOrder() {
    _secureRead(_orderKey).then((value) async {
      if (value != null && value.isNotEmpty) {
        try {
          List<_LocalPurchaseVerification> list = jsonDecode(value).map((e) => _LocalPurchaseVerification.fromJson(e)).toList();
          bool anyUseableNow = await Future.any(list.map((e) => _verifyServicingPeriod(e)));
          if (anyUseableNow) {
            _inServicingPeriod.add(true);
          }
        } on Exception catch (e) {
          logger.e(e);
        }
      } else {
        IOSPurchaseHelper.restorePurchases();
      }
    });
  }

  void _processTransaction(_LocalPurchaseVerification deliver, bool restore) async {
    bool valid = await _verifyPurchase(deliver);
    if (valid) {
      if (_verifyServicingPeriod(deliver)) {
        // 时间正确
        _inServicingPeriod.add(true);
        List<_LocalPurchaseVerification> list = [];
        var old = await _secureRead(_orderKey);
        if (old!= null && old.isNotEmpty) {
          list = jsonDecode(old).map((e) => _LocalPurchaseVerification.fromJson(e)).toList();
        }
        list.insert(0, deliver);
        _secureSave(_orderKey, jsonEncode(list.map((e) => e.toJson())));
        if (!restore && !_buying.isCompleted) {
          _buying.complete(true); // 标记操作成功完成
        }
      }
    } else if (!restore){
      // todo 提取国际化
      _buying.completeError("交易验证失败: ${deliver.productId}");
    }
  }


  // verify from apple
  _verifyPurchase(_LocalPurchaseVerification verification) async {
    return FlutterIapVerificator().verify(
        Uint8List.fromList(utf8.encode(verification.verificationData)));
  }

  _verifyServicingPeriod(_LocalPurchaseVerification verification) async {
    var legalTime = await retry(() async {
      Dio dio = Dio();
      Response response = await dio.get('https://www.apple.com');
      String dateHeaderValue = response.headers.value('date')!;
      DateTime responseDateTime = DateTime.parse(dateHeaderValue);
      DateTime currentDateTime = DateTime.now();
      Duration difference = currentDateTime.difference(responseDateTime);
      // 检查时间差是否超过1天
      if (difference.inDays.abs() > 1) {
        // todo 提取国际化
        showToast("Device time error, please check your device time");
        return false;
      }
      return true;
    });

    if (!legalTime) {
      // todo 提取国际化
      showToast("Check Device Time Error");
      return false;
    }

    var expireTime = DateTime.now().subtract(const Duration(minutes: 1));
    var purchaseTime = DateTime.fromMillisecondsSinceEpoch(verification.purchaseTime);

    expireTime = purchaseTime._copyWith(month: purchaseTime.month + verification.periodNum);
    return expireTime.isAfter(DateTime.now());
  }

  Future<Iterable<Map<String, String>>> fetchProductions() async {
    // net request with back
    return _kIds.map((e) => {"id": e, "price": "1\$", "name": "1\$ per month", "description": "webdav sync"});
  }

  void _secureSave(String key, String content) {
    _secureStorage.write(key: key, value: _encryptAES(content));
  }

  Future<String?> _secureRead(String key) async {
    var encryptedContent = await _secureStorage.read(key: key);
    if (encryptedContent == null) {
      return null;
    }
    return _decryptAES(encryptedContent);
  }
}


final _encrypter = Encrypter(AES(Key.fromUtf8('q3H6gSyhdp4eEyHQ')));

String _encryptAES(String plainText) {
  var iv = IV.fromSecureRandom(16);
  final encrypted = _encrypter.encrypt(plainText, iv: iv);
  return base64.encode(iv.bytes) + encrypted.base64;
}

String _decryptAES(String encrypted) {
  var iv = IV.fromSecureRandom(16);
  final ivLength = base64.encode(iv.bytes).length;
  final extractedIV =
  IV(Uint8List.fromList(base64.decode(encrypted.substring(0, ivLength))));
  final encryptedText = encrypted.substring(ivLength);
  return _encrypter.decrypt64(encryptedText, iv: extractedIV);
}

class _LocalPurchaseVerification {
  _LocalPurchaseVerification(
      {required this.verificationData,
        required this.productId,
        required this.purchaseTime,
        this.periodNum = 1});

  final String verificationData;
  final String productId;
  final int purchaseTime;
  final int periodNum;

  Map<String, dynamic> toJson() {
    return {
      "verificationData": verificationData,
      "productId": productId,
      "purchaseTime": purchaseTime,
    };
  }

  static _LocalPurchaseVerification fromJson(Map<String, dynamic> json) {
    return _LocalPurchaseVerification(
        verificationData: json["localVerificationData"],
        productId: json["productId"],
        purchaseTime: json["purchaseTime"]);
  }
}

extension _DateTimeCopy on DateTime {
  DateTime _copyWith({
    int? year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
    bool? isUtc,
  }) {
    return ((isUtc ?? this.isUtc) ? DateTime.utc : DateTime.new)(
      year ?? this.year,
      month ?? this.month,
      day ?? this.day,
      hour ?? this.hour,
      minute ?? this.minute,
      second ?? this.second,
      millisecond ?? this.millisecond,
      microsecond ?? this.microsecond,
    );
  }
}
