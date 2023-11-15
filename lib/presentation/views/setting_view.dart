// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:fluro/fluro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:ionicons/ionicons.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/setting/devtool_cubit.dart';
import 'package:pocket/presentation/cubits/setting/nsfw_blur_cubit.dart';
import 'package:pocket/presentation/cubits/webdav/webdav_cubit.dart';
import 'package:pocket/utils/logger.dart';
import 'package:tuple/tuple.dart';

import '../../config/application.dart';
import '../widgets/web_dav_widget.dart';
import 'tags_view.dart';

class NavigationDrawerView extends HookWidget {
  const NavigationDrawerView({super.key});

  @override
  Widget build(BuildContext context) {
    var navigationIndex = useState<int?>(null);
    var allMenus = useMemoized(() => createMenu(context), []);
    return BlocBuilder<DevtoolCubit, DevtoolState>(builder: (_, devtoolState) {
      var menus = allMenus.where((e) => !e.dev || devtoolState.show);
      return SizedBox(
        width: MediaQuery.of(context).size.width * 0.7,
        child: NavigationDrawer(
            onDestinationSelected: (index) {
              // close drawer
              Navigator.pop(context);
              menus.toList()[index].onTap(context);
            },
            selectedIndex: navigationIndex.value,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
                child: Text(
                  S.of(context).appName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ...menus
                  .map((e) => NavigationDrawerDestination(
                        label: Text(e.label),
                        icon: e.icon,
                        selectedIcon: e.selectedIcon,
                      ))
                  .expand((element) =>
                      [element, const Divider(indent: 28, endIndent: 28)])
                  .toList()
                ..removeLast(),
            ]),
      );
    });
  }
}

class _DrawerDestination {
  _DrawerDestination(this.label, this.icon, this.selectedIcon, this.onTap,
      {this.dev = false});

  final String label;
  final Widget icon;
  final Widget selectedIcon;
  final bool dev;
  final void Function(BuildContext context) onTap;
}

List<_DrawerDestination> createMenu(BuildContext context) {
  return [
    _DrawerDestination(
      S.of(context).menuTagPanel, // label
      const Icon(Ionicons.pricetag_outline), // icon
      const Icon(Ionicons.pricetag), // selectedIcon
      (BuildContext context) {
        showModalBottomSheet<void>(
          context: context,
          builder: (context) {
            return const TagsView();
          },
        );
      }, // onTap
    ),
    _DrawerDestination(
      S.of(context).menuSpiderStore, // label
      const Icon(Icons.storefront_outlined), // icon
      const Icon(Icons.storefront_rounded), // selectedIcon
      (BuildContext context) {
        Application.router.navigateTo(context, "/spiders",
            transition: TransitionType.inFromRight);
      }, // onTap
    ),
    _DrawerDestination(
        S.of(context).menuPendingTask,
        const Icon(Icons.pending_actions_outlined),
        const Icon(Icons.pending_actions_rounded), (context) {
      Application.router.navigateTo(context, "/pendings",
          transition: TransitionType.inFromRight);
    }),
    _DrawerDestination(
        S.of(context).menuWebDAV,
        const Icon(Icons.cloud_outlined),
        const Icon(Icons.cloud_rounded), (context) {
      Application.router
          .navigateTo(context, "/webdav", transition: TransitionType.inFromRight);
    }),
    _DrawerDestination(
        S.of(context).menuNsfwBlur,
        const Icon(Icons.blur_circular_outlined),
        const Icon(Icons.blur_circular_rounded), (context) {
      showDialog(
          context: context,
          builder: (BuildContext context) {
            return Align(
              alignment: Alignment.bottomCenter,
              child: BlocBuilder<NsfwBlurCubit, NsfwBlurState>(
                  builder: (_, state) {
                return Padding(
                  padding:
                      const EdgeInsets.only(bottom: 130, left: 10, right: 10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 60),
                    child: Card(
                      child: Slider(
                          value: state.blur,
                          divisions: 5,
                          min: 0,
                          max: 20,
                          onChanged: (value) {
                            BlocProvider.of<NsfwBlurCubit>(context)
                                .change(value);
                          }),
                    ),
                  ),
                );
              }),
            );
          });
    }),
    _DrawerDestination(
        S.of(context).menuBrowser,
        const Icon(Icons.open_in_browser_outlined),
        const Icon(Icons.open_in_browser_rounded), (context) {
      Application.router.navigateTo(context, "/browser",
          transition: TransitionType.inFromRight);
    }),
    _DrawerDestination(
        S.of(context).menuClearCookies,
        const Icon(Icons.cleaning_services_outlined),
        const Icon(Icons.cleaning_services_rounded), (context) {
      final CookieManager cookieManager = CookieManager.instance();
      cookieManager.deleteAllCookies().then((value) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).toastCookieRemoved),
          ),
        );
      }).onError((error, stackTrace) {
        logger.e("cookies remove error", error);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context).toastCookieRemovedError),
          ),
        );
      });
    }),
    _DrawerDestination(
        S.of(context).menuTaskLog,
        const Icon(Icons.feed_outlined),
        const Icon(Icons.feed_rounded), (context) {
      Application.router
          .navigateTo(context, "/log", transition: TransitionType.inFromRight);
    }, dev: true),
    _DrawerDestination(
        S.of(context).menuDevTool,
        const Icon(Icons.developer_mode_outlined),
        const Icon(Icons.developer_mode_rounded), (context) {
      Application.router.navigateTo(context, "/developer",
          transition: TransitionType.inFromRight);
    }, dev: true),
    _DrawerDestination(S.of(context).menuAbout, const Icon(Icons.help_outline),
        const Icon(Icons.help_rounded), (context) {
      Application.router.navigateTo(context, "/about",
          transition: TransitionType.inFromRight);
    })
  ];
}
