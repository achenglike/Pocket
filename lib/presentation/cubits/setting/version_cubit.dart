// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pocket/presentation/models/app_version_model.dart';
import 'package:pocket/utils/net/net_client.dart';

part 'version_state.dart';

class VersionCubit extends Cubit<VersionState> {
  VersionCubit() : super(const VersionState("", "")) {
    PackageInfo.fromPlatform().then((info) {
      emit(VersionState(info.version, info.buildNumber));
      remoteVersion();
    });
  }

  remoteVersion() async {
    var versions = await NetClient().get(
        "https://api.github.com/repos/achenglike/Pocket/releases",
        (data) => List<Version>.from(
            (data as List? ?? []).map((e) => Version.fromJson(e))));

    if (versions.isNotEmpty && versions.first.name != state.version) {
      emit(VersionState(state.version, state.buildNumber,
          newVersion: versions.first));
    }
  }
}
