// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket/domain/models/tag_model.dart';
import 'package:pocket/presentation/cubits/purchase/in_app_purchase_cubit.dart';
import 'package:pocket/presentation/views/about_view.dart';
import 'package:pocket/presentation/views/inapp_purchase_view.dart';
import 'package:pocket/presentation/views/inbrowser_view.dart';
import 'package:pocket/presentation/views/log_view.dart';
import 'package:pocket/presentation/views/manual_html_content.dart';
import 'package:pocket/presentation/views/pending_tasks_view.dart';
import 'package:pocket/presentation/views/photo_view.dart';
import 'package:pocket/presentation/views/search_view.dart';
import 'package:pocket/presentation/views/spiders_view.dart';
import 'package:pocket/presentation/views/task_view.dart';
import 'package:pocket/presentation/views/tasks_view.dart';
import 'package:pocket/presentation/views/webdav_view.dart';
import 'package:pocket/presentation/widgets/clipboard_listen_widget.dart';
import 'package:pocket/presentation/widgets/spider_init_widget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../presentation/cubits/webdav/webdav_cubit.dart';

class Routes {
  static GoRouter goRouter = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => SpiderInitWidget(ClipboardListenWidget(TasksView())),
    ),
    GoRoute(
      path: '/spiders',
      builder: (context, state) => const SpidersView(),
    ),
    GoRoute(
      path: '/pendings',
      builder: (context, state) => const PendingTasksView(),
    ),
    GoRoute(
      path: '/webdav',
      builder: (context, state) => const WebDAVView(),
      redirect: (BuildContext context, GoRouterState state) {
        if (!BlocProvider.of<InAppPurchaseCubit>(context).isPurchased()) {
          return '/purchase';
        } else {
          return null; // return "null" to display the intended route without redirecting
        }
      },
    ),
    GoRoute(
      path: '/browser',
      builder: (context, state) => const InBrowserView(),
    ),
    GoRoute(
      path: '/log',
      builder: (context, state) => const LogView(),
    ),
    GoRoute(
      path: '/developer',
      builder: (context, state) => const ManualHtmlContent(),
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) => AboutView(),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => SearchView(),
    ),
    GoRoute(
      path: '/purchase',
      builder: (context, state) => const InappPurchaseView(),
    ),
    GoRoute(
      path: '/tagtasks/:tag',
      builder: (context, state) {
        String? tag = state.pathParameters["tag"];
        if (tag != null) {
          return TagTasksView(Tag(0, tag));
        } else {
          throw ArgumentError("tag is null");
        }
      },
    ),
    GoRoute(
      path: '/detail_task/:id',
      builder: (context, state) {
        String? id = state.pathParameters["id"];
        return TaskView(id ?? "");
      },
    ),
    GoRoute(
      path: '/photo_view/:position/:path',
      pageBuilder: (context, state) {
        var encodeStr = state.pathParameters["path"] ?? "";
        String decodedText = utf8.decode(base64.decode(encodeStr));
        var paths = decodedText.split("&");
        var position = int.parse(state.pathParameters["position"] ?? "0");
        return CustomTransitionPage(
          key: state.pageKey,
          child: PhotoView(paths, position),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Change the opacity of the screen using a Curve based on the the animation's value
            return FadeTransition(
              opacity:
                  CurveTween(curve: Curves.easeInOutCirc).animate(animation),
              child: child,
            );
          },
        );
      },
    ),
  ]);
}

void previewPhoto(BuildContext context, List<String> imgs, int position) {
  var join = base64.encode(utf8.encode(imgs.join("&")));
  context.push("/photo_view/$position/$join");
}

Future<bool> openUrl(String url) async {
  if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
    return false;
  }
  return true;
}
