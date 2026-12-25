// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.



import '../models/cloud_sync_model.dart';

abstract class SyncCloudRepository {
  Future<void> connect(String url, String user, String password);

  Future<void> disconnect();

  Stream<List<SyncMedia>> syncMedias();

  Future<void> syncToCloud(List<SyncMedia> medias);

  Future<void> removeCloud(SyncMedia media);

  Future<void> downFromCloud(List<SyncMedia> medias);

  Stream<List<String>> synchronizingPending();
}
