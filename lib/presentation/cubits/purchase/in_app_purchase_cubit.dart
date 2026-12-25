// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/presentation/service/purchase_service.dart';

part 'in_app_purchase_state.dart';

class InAppPurchaseCubit extends Cubit<InAppPurchaseState> {
  final PurchaseService _purchaseService;
  InAppPurchaseCubit(this._purchaseService) : super(InAppPurchaseLoading()) {
    _purchaseService.fetchProductions().then((value) {
      emit(InAppPurchaseResult(value));
    }).catchError((e) {
      emit(InAppPurchaseError(e));
    });
  }

  void refresh() {
  //  todo implement
  }

  orderProduct(String productId) => _purchaseService.orderProduct(productId);
}