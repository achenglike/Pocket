// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'sync_pending_cubit.dart';

@immutable
abstract class SyncPendingState extends Equatable {
  final List<String> pending;
  final List<String> fail;

  const SyncPendingState({this.pending = const [], this.fail = const []});

  @override
  List<Object> get props => [pending, fail];
}

class SyncPendingInitial extends SyncPendingState {}

class SyncPendingValue extends SyncPendingState {
  const SyncPendingValue({super.pending, super.fail});
}
