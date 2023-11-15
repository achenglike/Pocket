// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:get_it/get_it.dart';
import 'package:pocket/data/datasources/local/database_service.dart';
import 'package:pocket/data/datasources/local/spider_service.dart';
import 'package:pocket/data/datasources/local/task_service.dart';
import 'package:pocket/data/datasources/local/webdav_service.dart';
import 'package:pocket/data/repositories/spider_repository_impl.dart';
import 'package:pocket/data/repositories/task_repository_impl.dart';
import 'package:pocket/data/repositories/tag_repository_impl.dart';
import 'package:pocket/data/repositories/webdav_repository_impl.dart';
import 'package:pocket/domain/repositories/tag_repository.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';
import 'package:pocket/domain/repositories/task_repository.dart';
import 'package:pocket/domain/repositories/webdav_repository.dart';
import 'package:pocket/presentation/service/nsfw_service.dart';
import 'package:pocket/utils/constants/strings.dart';

final locator = GetIt.instance;

Future<void> initializeDependencies() async {
  locator.registerSingleton<TaskService>(
    TaskService(),
  );

  locator.registerSingleton<SpiderService>(
    SpiderService(),
  );

  locator.registerSingleton<DatabaseService>(
      DatabaseService(await DatabaseService.initDatabase())
  );

  locator.registerSingleton<TaskRepository>(
    TaskRepositoryImpl(locator<TaskService>(), locator<DatabaseService>()),
  );

  locator.registerSingleton<SpiderRepository>(
    SpiderRepositoryImpl(locator<SpiderService>()),
  );

  locator.registerSingleton<TagRepository>(
    TagRepositoryImpl(locator<DatabaseService>(), locator<TaskService>(), locator<SpiderService>()),
  );

  locator.registerSingleton<WebDAVService>(
    WebDAVService(),
  );

  locator.registerSingleton<WebDAVRepository>(
      WebDAVRepositoryImpl(locator<WebDAVService>()),
  );

  locator.registerSingleton<NsfwService>(
    NsfwService()..init(nsfwModel),
  );
}
