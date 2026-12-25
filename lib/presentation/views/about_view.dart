// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_update/flutter_app_update.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/config/routes.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/setting/devtool_cubit.dart';
import 'package:pocket/presentation/cubits/setting/version_cubit.dart';
import 'package:pocket/presentation/models/app_version_model.dart';
import 'package:pocket/utils/extensions/github_proxy_extensions.dart';

class AboutView extends HookWidget {
  final int _logoClickCounts = 8;
  final List<int> _clickTimes = [];

  AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).titleAbout),
      ),
      body: Stack(
        children: [
          Positioned(
              left: 0,
              top: -20,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => _logoTap(context),
                  child: Image.asset(
                    _assetLogo(context),
                    width: 200,
                    height: 200,
                  ),
                ),
              )),
          Positioned(
            left: 0,
            top: 160,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  S.of(context).appName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(
                  height: 8,
                ),
                BlocBuilder<VersionCubit, VersionState>(builder: (_, state) {
                  String version = state.version;
                  String buildNumber = state.buildNumber;
                  Version? newVersion = state.newVersion;
                  if (newVersion != null) {
                    return InkWell(
                      child: Badge(
                        label: const Text("New"),
                        offset: const Offset(16, -4),
                        child: Text(
                          S.of(context).fmtVersion("$version $buildNumber"),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                      onTap: () {
                        _updateDialog(context, newVersion);
                      },
                    );
                  } else {
                    return Text(
                      S.of(context).fmtVersion("$version $buildNumber"),
                      style: Theme.of(context).textTheme.labelSmall,
                    );
                  }
                }),
                const SizedBox(
                  height: 4,
                ),
                Text(
                  S.of(context).fmtLicense("AGPL-3.0"),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          Positioned(
              left: 0,
              top: 260,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: IconButton(
                          iconSize: 42,
                          onPressed: () =>
                              openUrl("https://t.me/opensourcepocket"),
                          icon: const Icon(
                              IconData(0xf0586, fontFamily: 'MaterialIcons'))),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: IconButton(
                          iconSize: 40,
                          onPressed: () =>
                              openUrl("https://github.com/achenglike/Pocket"),
                          icon: const Icon(Ionicons.logo_github)),
                    ),
                  ],
                ),
              )),
          Positioned(
              left: 0,
              bottom: 10,
              right: 0,
              child: Center(
                child: Text(
                  "https://github.com/achenglike",
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              )),
        ],
      ),
    );
  }

  void _updateDialog(BuildContext context, Version newVersion) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(S.of(context).titleUpdate),
            content: Text(newVersion.body),
            actions: <Widget>[
              TextButton(
                child:
                    Text(MaterialLocalizations.of(context).cancelButtonLabel),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: Text(MaterialLocalizations.of(context).okButtonLabel),
                onPressed: () {
                  Navigator.of(context).pop(true);
                  _appUpdate(newVersion);
                },
              ),
            ],
          );
        });
  }

  _appUpdate(Version newVersion) async {
    var asset = newVersion.assets.first;
    if (Platform.isAndroid) {
      var info = await DeviceInfoPlugin().androidInfo;
      var bestSupport = info.supportedAbis.first.toLowerCase();
      if (bestSupport == "arm64-v8a") {
        asset = newVersion.assets.firstWhere((element) => element.name.contains("arm64-v8a"));
      } else if (bestSupport == "x86_64 ") {
        asset = newVersion.assets.firstWhere((element) => element.name.contains("x86_64"));
      } else {
        asset = newVersion.assets.firstWhere((element) => element.name.contains("armeabi-v7a"));
      }
    }
    UpdateModel model = UpdateModel(
      await asset.browserDownloadUrl.proxy(),
      asset.name,
      "ic_launcher",
      'https://itunes.apple.com/',
    );
    AzhonAppUpdate.update(model).then((value) => debugPrint('$value'));
  }

  _assetLogo(BuildContext context) {
    var isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? "assets/images/logo-dark-bg-transparent.png"
        : "assets/images/logo-bg-transparent.png";
  }

  _logoTap(BuildContext context) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _clickTimes.add(now);
    if (_clickTimes.length > _logoClickCounts) {
      _clickTimes.removeAt(0);
    }
    if (_clickTimes.length == _logoClickCounts &&
        now - _clickTimes.first <= const Duration(seconds: 3).inMilliseconds) {
      _clickTimes.clear();
      var show = BlocProvider.of<DevtoolCubit>(context).toggleDevTool();
      showToast(show ? S.of(context).menuDevToolShow : S.of(context).menuDevToolHide);
    }
  }
}
