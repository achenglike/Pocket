// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';
import 'package:fluro/fluro.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import './route_handlers.dart';
import 'application.dart';

class Routes {
  static void configureRoutes(FluroRouter router) {
    router.notFoundHandler = Handler(
        handlerFunc: (BuildContext? context, Map<String, List<String>> params) {
      print("ROUTE WAS NOT FOUND !!!");
      return;
    });
    router.define("/", handler: rootHandler);
    router.define("/tagtasks/:tag", handler: tagTasksHandler);
    router.define("/search", handler: searchHandler);
    router.define("/log", handler: logHandler);
    router.define("/developer", handler: developerHandler);
    router.define("/browser", handler: browserHandler);
    router.define("/about", handler: aboutHandler);
    router.define("/pendings", handler: pendingHandler);
    router.define("/spiders", handler: spidersHandler);
    router.define("/detail_task/:id", handler: taskHandler);
    router.define("/photo_view/:position/:path",
      handler: photoViewHandler,
      transitionType: TransitionType.custom,
      transitionBuilder: _scaleTransition(),
    );
    router.define("/webdav", handler: webDAVHandler);
  }
}

// scale animation
RouteTransitionsBuilder _scaleTransition() {
  return (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    return ScaleTransition(
      scale: Tween<double>(
        begin: 0.1,
        end: 1.0,
      ).animate(animation),
      child: child,
    );
  };
}

void previewPhoto(BuildContext context, List<String> imgs, int position) {
  var join = base64.encode(utf8.encode(imgs.join("&")));
  Application.router.navigateTo(context, "/photo_view/$position/$join",
      transition: TransitionType.fadeIn);
}

Future<bool> openUrl(String url) async {
  if (!await launchUrl(Uri.parse(url),
      mode: LaunchMode.externalApplication)) {
    return false;
  }
  return true;
}