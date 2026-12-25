// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/domain/repositories/tag_repository.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';
import 'package:pocket/domain/repositories/task_repository.dart';
import 'package:pocket/domain/repositories/sync_cloud_repository.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/clipboard/clipboard_cubit.dart';
import 'package:pocket/presentation/cubits/purchase/in_app_purchase_cubit.dart';
import 'package:pocket/presentation/cubits/setting/devtool_cubit.dart';
import 'package:pocket/presentation/cubits/setting/nsfw_blur_cubit.dart';
import 'package:pocket/presentation/cubits/spider/spiders_init_cubit.dart';
import 'package:pocket/presentation/cubits/spider/spiders_local_cubit.dart';
import 'package:pocket/presentation/cubits/spider/spiders_net_cubit.dart';
import 'package:pocket/presentation/cubits/spider/url_content_cubit.dart';
import 'package:pocket/presentation/cubits/tag/tags_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/fail_tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/pending_tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/search_tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/tag_tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/task_complete_event_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/task_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/task_download_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/task_size_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/tasks_cubit.dart';
import 'package:pocket/presentation/cubits/tasks/url_parsing_cubit.dart';
import 'package:pocket/presentation/cubits/tool/log_cubit.dart';
import 'package:pocket/presentation/cubits/url/pre_url_cubit.dart';
import 'package:pocket/presentation/cubits/setting/version_cubit.dart';
import 'package:pocket/presentation/cubits/webdav/sync_pending_cubit.dart';
import 'package:pocket/presentation/cubits/webdav/webdav_cubit.dart';
import 'package:pocket/presentation/service/purchase_service.dart';
import 'package:pocket/utils/constants/color.dart';

import 'config/application.dart';
import 'config/routes.dart';
import 'locator.dart';

void main() async {
  // debugPaintSizeEnabled = !kReleaseMode;
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  await GetStorage.init();
  if (Platform.isAndroid) {
    await AndroidInAppWebViewController.setWebContentsDebuggingEnabled(true);
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => ClipboardCubit(),
        ),
        BlocProvider(
          create: (context) => TasksCubit(
            locator<TaskRepository>(),
          )..getSuccessTasks(),
        ),
        BlocProvider(
          create: (context) => PendingTasksCubit(
            locator<TaskRepository>(),
            locator<SpiderRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => FailTasksCubit(
            locator<TaskRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => TaskCubit(
            locator<TaskRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => TaskDownloadCubit(
            locator<TaskRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => TaskSizeCubit(
            locator<TaskRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => UrlParsingCubit(
            locator<SpiderRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => PreUrlCubit(
            locator<SpiderRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => SpidersLocalCubit(
            locator<SpiderRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => SpidersNetCubit(
            locator<SpiderRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => SpidersInitCubit(
            locator<SpiderRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => UrlContentCubit(
            locator<SpiderRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => TagsCubit(
            locator<TagRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => TagTasksCubit(
            locator<TaskRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => SearchTasksCubit(
            locator<TaskRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => TaskCompleteEventCubit(
            locator<TaskRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => WebDAVCubit(
            locator<SyncCloudRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => SyncPendingCubit(
            locator<SyncCloudRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => LogCubit(),
        ),
        BlocProvider(
          create: (context) => NsfwBlurCubit(),
        ),
        BlocProvider(
          create: (context) => VersionCubit(),
        ),
        BlocProvider(
          create: (context) => DevtoolCubit(),
        ),
        BlocProvider(
          create: (context) => InAppPurchaseCubit(
            locator<PurchaseService>(),
          ),
        ),
      ],
      child: OKToast(
          child: ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (BuildContext context, Widget? child) {
          SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ));
          return MaterialApp.router(
            routerConfig: Routes.goRouter,
            title: 'Pocket',
            themeMode: ThemeMode.system,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorSchemeSeed: primaryColor,
              useMaterial3: true,
              brightness: Brightness.light,
            ),
            darkTheme: ThemeData(
              colorSchemeSeed: primaryColor,
              useMaterial3: true,
              brightness: Brightness.dark,
            ),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate
            ],
            supportedLocales: [...S.delegate.supportedLocales],
          );
        },
      )),
    );
  }
}
