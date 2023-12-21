// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/utils/logger.dart';

part 'in_app_purchase_state.dart';

class InAppPurchaseCubit extends Cubit<InAppPurchaseState> {
  final String _orderKey = "orderInfo";

  final _secureStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ));

  late StreamSubscription<List<PurchaseDetails>> _subscription;

  InAppPurchaseCubit() : super(InAppPurchaseInitial()) {
    _listenPurchase();
    _readCache();
  }

  void _readCache() {
    _secureStorage.read(key: _orderKey).then((value) {
      if (value != null && value.isNotEmpty) {
        try {
          PurchaseDetails purchaseDetails =
              (jsonDecode(value) as PurchaseDetails);
          // todo 校验合法性质 时间范围
          emit(const InAppPurchaseResult(true));
        } on Exception catch (e) {
          logger.e(e);
        }
      } else {
        // todo await InAppPurchase.instance.restorePurchases();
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
          emit(InAppPurchaseInitial());
          _handleError(purchaseDetails.error!);
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          bool valid = await _verifyPurchase(purchaseDetails);
          if (valid) {
            // todo 校验合法性质 时间范围
            emit(const InAppPurchaseResult(true));
            _deliverProduct(purchaseDetails);
          } else {
            emit(InAppPurchaseInitial());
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

  void _deliverProduct(PurchaseDetails purchaseDetails) {
    _secureStorage.write(key: _orderKey, value: jsonEncode(purchaseDetails));
  }

  void _handleInvalidPurchase(PurchaseDetails purchaseDetails) {
    showToast('Invalid Purchase for ${purchaseDetails.productID}');
  }

  _verifyPurchase(PurchaseDetails purchaseDetails) {
    logger.e(purchaseDetails);
    return true;
  }

  bool isPurchased() {
    // todo refactor to future wait for cache info
    return state is InAppPurchaseResult && (state as InAppPurchaseResult).purchased;
  }
}
