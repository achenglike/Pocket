// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/webdav/webdav_cubit.dart';
import 'package:pocket/presentation/widgets/sync_item_widget.dart';
import 'package:pocket/presentation/widgets/web_dav_widget.dart';
import 'package:pocket/utils/logger.dart';

class WebDAVView extends HookWidget {
  const WebDAVView({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      var webDAVCubit = BlocProvider.of<WebDAVCubit>(context);
      if (WebDAVHelper.isStoredUserInfo() && WebDAVHelper.isAutoConnect()) {
        webDAVCubit.autoConnect().then((connected) {
          if (!connected) {
            webDAVLoginDialog(context, webDAVCubit, onCancel: () => Navigator.of(context).pop());
          }
        });
      } else {
        webDAVLoginDialog(context, webDAVCubit, onCancel: () => Navigator.of(context).pop());
      }
    });
    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.of(context).titleWebDAV,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            onPressed: () async {
              BlocProvider.of<WebDAVCubit>(context).syncAllToCloud();
            },
          ),
          IconButton(
            icon: const Icon(Icons.cloud_download),
            onPressed: () async {
              BlocProvider.of<WebDAVCubit>(context).downAllFromCloud();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              BlocProvider.of<WebDAVCubit>(context).logoutWebDav().then((value) => Navigator.of(context).pop());
            },
          ),
        ],
      ),
      body: BlocBuilder<WebDAVCubit, WebDAVState>(builder: (_, localState) {
        switch (localState.runtimeType) {
          case WebDAVInit:
            return const Center(child: CupertinoActivityIndicator());
          case WebDAVFail:
            showToast(S.of(context).webDAVConnectFail);
            return const Center(child: CupertinoActivityIndicator());
          case WebDAVValue:
            if (localState.medias.isEmpty) {
              return Center(
                child: Text(S.of(context).pageStateEmpty),
              );
            } else {
              var medias = localState.medias;
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                itemCount: medias.length,
                itemBuilder: (_, index) {
                  return SyncItemWidget(
                    key: Key(medias[index].mediaId),
                    media: medias[index],
                    onUpload: (media) => BlocProvider.of<WebDAVCubit>(context)
                        .syncToCloud(media),
                    onRemoteDelete: (media) =>
                        BlocProvider.of<WebDAVCubit>(context)
                            .removeCloud(media),
                    onDownload: (media) => BlocProvider.of<WebDAVCubit>(context)
                        .downFromCloud(media),
                  );
                },
              );
            }
          default:
            return const SizedBox();
        }
      }),
    );
  }
}
