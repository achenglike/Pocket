// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'in_app_purchase_cubit.dart';

abstract class InAppPurchaseState extends Equatable {
  const InAppPurchaseState();
}

class InAppPurchaseInitial extends InAppPurchaseState {
  @override
  List<Object> get props => [];
}

class InAppPurchaseLoading extends InAppPurchaseState {
  @override
  List<Object> get props => [];
}

class InAppPurchaseResult extends InAppPurchaseState {
  final bool purchased;

  const InAppPurchaseResult(this.purchased);

  @override
  List<Object> get props => [purchased];
}

class InAppPurchaseError extends InAppPurchaseState {
  final Exception exception;

  const InAppPurchaseError(this.exception);

  @override
  List<Object> get props => [exception];
}
