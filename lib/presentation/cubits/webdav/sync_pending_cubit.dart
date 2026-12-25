// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:pocket/domain/repositories/sync_cloud_repository.dart';

part 'sync_pending_state.dart';

class SyncPendingCubit extends Cubit<SyncPendingState> {
  final SyncCloudRepository _webDAVRepository;

  SyncPendingCubit(this._webDAVRepository) : super(SyncPendingInitial()) {
    _webDAVRepository.synchronizingPending().listen((event) {
      emit(SyncPendingValue(pending: event, fail: const []));
    });
  }
}
