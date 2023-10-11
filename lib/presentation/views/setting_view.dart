import 'package:fluro/fluro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pocket/presentation/cubits/setting/nsfw_blur_cubit.dart';
import 'package:pocket/utils/logger.dart';

import '../../config/application.dart';
import 'tags_view.dart';

class NavigationDrawerView extends HookWidget {
  const NavigationDrawerView({super.key});

  @override
  Widget build(BuildContext context) {
    var navigationIndex = useState<int?>(null);
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.7,
      child: NavigationDrawer(
          onDestinationSelected: (index) {
            // close drawer
            Navigator.pop(context);
            _destinations.toList()[index].onTap(context);
          },
          selectedIndex: navigationIndex.value,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
              child: Text(
                'Pocket',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ..._destinations
                .map((e) => NavigationDrawerDestination(
              label: Text(e.label),
              icon: e.icon,
              selectedIcon: e.selectedIcon,
            ))
                .expand((element) =>
            [element, const Divider(indent: 28, endIndent: 28)])
                .toList()..removeLast(),
          ]),
    );
  }
}

class _DrawerDestination {
  _DrawerDestination(this.label, this.icon, this.selectedIcon, this.onTap);

  final String label;
  final Widget icon;
  final Widget selectedIcon;
  final void Function(BuildContext context) onTap;
}

List<_DrawerDestination> _destinations = <_DrawerDestination>[
  _DrawerDestination(
    'Tag Panel', // label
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
    'Spider Store', // label
    const Icon(Icons.storefront_outlined), // icon
    const Icon(Icons.storefront_rounded), // selectedIcon
    (BuildContext context) {
      Application.router.navigateTo(context, "/spiders",
          transition: TransitionType.inFromRight);
    }, // onTap
  ),
  _DrawerDestination(
      "Pending Tasks",
      const Icon(Icons.pending_actions_outlined),
      const Icon(Icons.pending_actions_rounded), (context) {
    Application.router.navigateTo(context, "/pendings",
        transition: TransitionType.inFromRight);
  }),
  _DrawerDestination(
      "Nsfw Cover Blur",
      const Icon(Icons.blur_circular_outlined),
      const Icon(Icons.blur_circular_rounded), (context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return Align(alignment: Alignment.bottomCenter,
            child: BlocBuilder<NsfwBlurCubit, NsfwBlurState>(builder: (_, state) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 130, left: 10, right: 10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 60),
                  child: Card(
                    child: Slider(
                        value: state.blur,
                        divisions: 5,
                        min: 0,
                        max: 20,
                        onChanged: (value) {
                          BlocProvider.of<NsfwBlurCubit>(context).change(value);
                        }),
                  ),
                ),
              );
            }),
          );
          return AlertDialog(
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            content:
            BlocBuilder<NsfwBlurCubit, NsfwBlurState>(builder: (_, state) {
              return ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 30),
                child: Slider(
                    value: state.blur,
                    divisions: 5,
                    min: 0,
                    max: 20,
                    onChanged: (value) {
                      BlocProvider.of<NsfwBlurCubit>(context).change(value);
                    }),
              );
            }),
          );
        });
  }),
  _DrawerDestination(
      "InApp Browser",
      const Icon(Icons.open_in_browser_outlined),
      const Icon(Icons.open_in_browser_rounded), (context) {
    Application.router.navigateTo(context, "/browser",
        transition: TransitionType.inFromRight);
  }),
  _DrawerDestination(
      "Clear Cookies",
      const Icon(Icons.cleaning_services_outlined),
      const Icon(Icons.cleaning_services_rounded), (context) {
    final CookieManager cookieManager = CookieManager.instance();
    cookieManager.deleteAllCookies().then((value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('all cookies removed'),
        ),
      );
    }).onError((error, stackTrace) {
      logger.e("cookies remove error", error);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('cookies remove error'),
        ),
      );
    });
  }),
  _DrawerDestination("Task Log", const Icon(Icons.feed_outlined),
      const Icon(Icons.feed_rounded), (context) {
    Application.router
        .navigateTo(context, "/log", transition: TransitionType.inFromRight);
  }),
  _DrawerDestination(
      "Developer Tool",
      const Icon(Icons.developer_mode_outlined),
      const Icon(Icons.developer_mode_rounded), (context) {
    Application.router.navigateTo(context, "/developer",
        transition: TransitionType.inFromRight);
  })
];