// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_iap_verificator/flutter_iap_verificator.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:oktoast/oktoast.dart';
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
    _secureStorage.read(key: _orderKey).then((value) {
      if (value != null && value.isNotEmpty) {
        try {
          var deliver = _LocalPurchaseVerification.fromJson(jsonDecode(value));
          if (_validateDeliver(deliver)) {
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
          emit(InAppPurchaseError(Exception("${purchaseDetails.error?.code} ${purchaseDetails.error?.message}")));
          _handleError(purchaseDetails.error!);
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          bool valid = await _verifyPurchase(purchaseDetails);
          if (valid) {
            var purchaseID = purchaseDetails.purchaseID;
            var transactionDate = purchaseDetails.transactionDate;
            if (purchaseID == null || transactionDate == null) {
              emit(InAppPurchaseError(Exception("illegal purchase id:$purchaseID or date:$transactionDate")));
            } else {
              var deliver = _productToDeliver(purchaseDetails, purchaseID, transactionDate);
              if (_validateDeliver(deliver)) {
                emit(const InAppPurchaseResult(true));
                _deliverProduct(deliver);
              } else {
                emit(InAppPurchaseError(Exception("validate deliver fail")));
              }
            }
          } else {
            emit(InAppPurchaseError(Exception("purchase valid fail")));
            _handleInvalidPurchase(purchaseDetails);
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

  bool _validateDeliver(_LocalPurchaseVerification deliver) {
    return true;
  }

  _LocalPurchaseVerification _productToDeliver(PurchaseDetails purchaseDetails, String purchaseID, String transactionDate) {
    return _LocalPurchaseVerification(
        localVerificationData: purchaseDetails.verificationData.localVerificationData,
        source: purchaseDetails.verificationData.source,
        purchaseId: purchaseID,
        productId: purchaseDetails.productID,
        purchaseTime: transactionDate,
        periodNum: 1,
        periodUnit: _PeriodUnit.day
    );
  }
  void _deliverProduct(_LocalPurchaseVerification deliver) {
    // todo refactor: save deliver list
    _secureStorage.write(key: _orderKey, value: jsonEncode(deliver.toJson()));
  }

  void _handleInvalidPurchase(PurchaseDetails purchaseDetails) {
    showToast('Invalid Purchase for ${purchaseDetails.productID}');
  }

  _verifyPurchase(PurchaseDetails purchaseDetails) {
    purchaseDetails.verificationData;
    logger.e(purchaseDetails.productID);
    logger.e(purchaseDetails.purchaseID);
    logger.e(purchaseDetails.transactionDate);
    logger.e(purchaseDetails.verificationData.source);
    logger.e(purchaseDetails.verificationData.localVerificationData);
    logger.e(purchaseDetails.verificationData.serverVerificationData);
    return FlutterIapVerificator().verify(Uint8List.fromList(utf8.encode(purchaseDetails.verificationData.localVerificationData)));
  }

  bool isPurchased() {
    return state is InAppPurchaseResult && (state as InAppPurchaseResult).purchased;
  }

  Future<ProductDetailsResponse> fetchProductions() {
    return InAppPurchase.instance.queryProductDetails(_kIds);
  }
}

class _LocalPurchaseVerification {
  _LocalPurchaseVerification({
    required this.localVerificationData,
    required this.source,
    required this.purchaseId,
    required this.productId,
    required this.purchaseTime,
    required this.periodUnit,
    required this.periodNum
  });

  final String localVerificationData;
  final String source;
  final String purchaseId;
  final String productId;
  final String purchaseTime;
  final _PeriodUnit periodUnit;
  final int periodNum;

  Map<String, dynamic> toJson() {
    return {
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
      localVerificationData: json["localVerificationData"],
      source: json["source"],
      purchaseId: json["purchaseId"],
      productId: json["productId"],
      purchaseTime: json["purchaseTime"],
      periodUnit: _PeriodUnit.values.firstWhere((e) => e.toString() == json["periodUnit"]),
      periodNum: json["periodNum"]);
    }
}

enum _PeriodUnit {
  day,
  week,
  month,
  year,
}

