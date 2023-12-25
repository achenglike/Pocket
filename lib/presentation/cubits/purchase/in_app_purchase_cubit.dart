// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:encrypt/encrypt.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_iap_verificator/flutter_iap_verificator.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/utils/functions.dart';
import 'package:pocket/utils/logger.dart';

part 'in_app_purchase_state.dart';

class InAppPurchaseCubit extends Cubit<InAppPurchaseState> {
  final Set<String> _kIds = <String>{'product1', 'product2'};
  final String _orderKey = "orderInfo";

  final _secureStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ));

  late StreamSubscription<List<PurchaseDetails>> _subscription;

  InAppPurchaseCubit() : super(InAppPurchaseInitial()) {
    _listenPurchase();
  }

  void loadOrder() {
    _secureRead(_orderKey).then((value) async {
      if (value != null && value.isNotEmpty) {
        try {
          List<_LocalPurchaseVerification> list = jsonDecode(value).map((e) => _LocalPurchaseVerification.fromJson(e)).toList();
          bool anyUseableNow = await Future.any(list.map((e) => _verifyPurchase(e)));
          if (anyUseableNow) {
            emit(const InAppPurchaseResult(true));
          }
        } on Exception catch (e) {
          logger.e(e);
        }
      } else {
        InAppPurchase.instance.restorePurchases();
      }
    });
  }

  void _listenPurchase() {
    final purchaseUpdated = InAppPurchase.instance.purchaseStream;
    _subscription = purchaseUpdated.listen((purchaseDetailsList) {
      _listenToPurchaseUpdated(purchaseDetailsList);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      showToast(error);
    });
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    purchaseDetailsList.forEach((PurchaseDetails purchaseDetails) async {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        emit(InAppPurchaseLoading());
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          emit(InAppPurchaseError(Exception(
              "${purchaseDetails.error?.code} ${purchaseDetails.error?.message}")));
          _handleError(purchaseDetails.error!);
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          var purchaseID = purchaseDetails.purchaseID;
          var transactionDate = purchaseDetails.transactionDate;
          if (purchaseID == null || transactionDate == null) {
            emit(InAppPurchaseError(Exception(
                "illegal purchase id:$purchaseID or date:$transactionDate")));
          } else {
            var deliver =
                _productToDeliver(purchaseDetails, purchaseID, transactionDate);
            bool valid = await _verifyPurchase(deliver);
            if (valid) {
              emit(const InAppPurchaseResult(true));
              await _deliverProduct(deliver);
            } else {
              emit(InAppPurchaseError(Exception("purchase valid fail")));
              _handleInvalidPurchase(purchaseDetails);
            }
          }
        }
        if (purchaseDetails.pendingCompletePurchase) {
          await InAppPurchase.instance.completePurchase(purchaseDetails);
        }
      }
    });
  }

  void _handleError(IAPError iapError) {
    showToast(iapError.message);
  }

  _LocalPurchaseVerification _productToDeliver(PurchaseDetails purchaseDetails,
      String purchaseID, String transactionDate) {
    return _LocalPurchaseVerification(
        serverVerificationData:
            purchaseDetails.verificationData.serverVerificationData,
        localVerificationData:
            purchaseDetails.verificationData.localVerificationData,
        source: purchaseDetails.verificationData.source,
        purchaseId: purchaseID,
        productId: purchaseDetails.productID,
        purchaseTime: transactionDate,
        periodNum: 1,
        periodUnit: _PeriodUnit.day);
  }

  _deliverProduct(_LocalPurchaseVerification deliver) async {
    List<_LocalPurchaseVerification> list = [];
    var old = await _secureRead(_orderKey);
    if (old!= null && old.isNotEmpty) {
      list = jsonDecode(old).map((e) => _LocalPurchaseVerification.fromJson(e)).toList();
    }
    list.insert(0, deliver);
    _secureSave(_orderKey, jsonEncode(list.map((e) => e.toJson())));
  }

  void _handleInvalidPurchase(PurchaseDetails purchaseDetails) {
    showToast('Invalid Purchase for ${purchaseDetails.productID}');
  }

  _verifyPurchase(_LocalPurchaseVerification verification) async {
    var legalTime = await retry(() async {
      Dio dio = Dio();
      Response response = await dio.get('https://www.apple.com');
      String dateHeaderValue = response.headers.value('date')!;
      DateTime responseDateTime = DateTime.parse(dateHeaderValue);
      DateTime currentDateTime = DateTime.now();
      Duration difference = currentDateTime.difference(responseDateTime);
      // 检查时间差是否超过1天
      if (difference.inDays.abs() > 1) {
        showToast("Device time error, please check your device time");
        return false;
      }
      return true;
    });

    if (!legalTime) {
      showToast("Check Device Time Error");
      return false;
    }

    // todo verify order time and service period
    return FlutterIapVerificator().verify(
        Uint8List.fromList(utf8.encode(verification.localVerificationData)));
  }

  bool isPurchased() {
    return state is InAppPurchaseResult &&
        (state as InAppPurchaseResult).purchased;
  }

  Future<ProductDetailsResponse> fetchProductions() {
    return InAppPurchase.instance.queryProductDetails(_kIds);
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

class _LocalPurchaseVerification {
  _LocalPurchaseVerification(
      {required this.serverVerificationData,
      required this.localVerificationData,
      required this.source,
      required this.purchaseId,
      required this.productId,
      required this.purchaseTime,
      required this.periodUnit,
      required this.periodNum});

  final String serverVerificationData;
  final String localVerificationData;
  final String source;
  final String purchaseId;
  final String productId;
  final String purchaseTime;
  final _PeriodUnit periodUnit;
  final int periodNum;

  Map<String, dynamic> toJson() {
    return {
      "serverVerificationData": serverVerificationData,
      "localVerificationData": localVerificationData,
      "source": source,
      "purchaseId": purchaseId,
      "productId": productId,
      "purchaseTime": purchaseTime,
      "periodUnit": periodUnit.toString(),
      "periodNum": periodNum,
    };
  }

  static _LocalPurchaseVerification fromJson(Map<String, dynamic> json) {
    return _LocalPurchaseVerification(
        serverVerificationData: json["serverVerificationData"],
        localVerificationData: json["localVerificationData"],
        source: json["source"],
        purchaseId: json["purchaseId"],
        productId: json["productId"],
        purchaseTime: json["purchaseTime"],
        periodUnit: _PeriodUnit.values
            .firstWhere((e) => e.toString() == json["periodUnit"]),
        periodNum: json["periodNum"]);
  }
}

enum _PeriodUnit {
  day,
  week,
  month,
  year,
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
