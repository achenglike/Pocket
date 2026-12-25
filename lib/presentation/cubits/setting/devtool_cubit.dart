// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:get_storage/get_storage.dart';

part 'devtool_state.dart';

const String _devKey = "devToolShow";

class DevtoolCubit extends Cubit<DevtoolState> {
  DevtoolCubit() : super(DevtoolState(GetStorage().read(_devKey) ?? false));

  bool toggleDevTool() {
    var newState = !state.show;
    emit(DevtoolState(newState));
    GetStorage().write(_devKey, newState);
    return newState;
  }

  bool devToolShowed() => state.show;
}
