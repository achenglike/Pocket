// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pocket/config/routes.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/utils/net/net_client.dart';

class AboutView extends HookWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    var version = useState("");
    var buildNumber = useState("");

    useEffect(() {
      PackageInfo.fromPlatform().then((info) {
        version.value = info.version;
        buildNumber.value = info.buildNumber;
      });
      // fetch version
      // Client().get("https://api.github.com/repos/Kr328/ClashForAndroid/releases", (data) => null)
      return null;
    });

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
                child: Image.asset(
                  _assetLogo(context),
                  width: 200,
                  height: 200,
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
                Text(
                  S
                      .of(context)
                      .fmtVersion("${version.value} ${buildNumber.value}"),
                  style: Theme.of(context).textTheme.labelSmall,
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
                          onPressed: () {},
                          icon: const Icon(
                              IconData(0xf0586, fontFamily: 'MaterialIcons'))),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: IconButton(
                          iconSize: 40,
                          onPressed: () => openUrl("https://github.com/AGMAIL/Pocket"),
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
                  "https://github.com/AGMAIL",
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              )),
        ],
      ),
    );
  }

  _assetLogo(BuildContext context) {
    var isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? "assets/images/logo-dark-bg-transparent.png"
        : "assets/images/logo-bg-transparent.png";
  }
}
