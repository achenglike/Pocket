// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:clipboard/clipboard.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/string.dart';


part 'clipboard_state.dart';

class ClipboardCubit extends Cubit<ClipboardState> {
  String? _lastPast;
  ClipboardCubit() : super(ClipboardInitial()) {
    FGBGEvents.stream.listen((event) async {
      if (event == FGBGType.foreground) {
        await Future.delayed(const Duration(seconds: 1));
        var info = await FlutterClipboard.paste();
        var url = extractUrl(info);
        if (url != null && url != _lastPast) {
          _lastPast = url;
          emit(ClipboardValue(info, url));
        }
      }
    });
  }
}
