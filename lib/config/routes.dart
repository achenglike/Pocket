import 'package:fluro/fluro.dart';
import 'package:flutter/material.dart';

import './route_handlers.dart';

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
    router.define("/developer", handler: developerHandler);
    router.define("/pendings", handler: pendingHandler);
    router.define("/spiders", handler: spidersHandler);
    router.define("/detail_task/:id", handler: taskHandler);
    router.define("/photo_view/:position/:path",
      handler: photoViewHandler,
      transitionType: TransitionType.custom,
      transitionBuilder: _scaleTransition(),
    );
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