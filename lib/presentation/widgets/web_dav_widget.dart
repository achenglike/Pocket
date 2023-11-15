// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/webdav/webdav_cubit.dart';
import 'package:pocket/utils/logger.dart';
import 'package:tuple/tuple.dart';

Future<bool?> webDAVLoginDialog(BuildContext context, WebDAVCubit webDAVCubit) {
  TextEditingController _urlEditController =
      TextEditingController(text: WebDAVHelper.getUrl());
  TextEditingController _userEditController =
      TextEditingController(text: WebDAVHelper.getUser());
  TextEditingController _passwordEditController =
      TextEditingController(text: WebDAVHelper.getPassword());
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(S.of(context).webDAVSetTitle),
      content: IntrinsicHeight(
        child: Column(
          children: [
            TextField(
              controller: _urlEditController,
              decoration: InputDecoration(
                  hintText: S.of(context).webDAVUrl,
                  helperStyle: const TextStyle(overflow: TextOverflow.visible),
                  filled: true,
                  border: const UnderlineInputBorder()),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 12),
              child: TextField(
                controller: _userEditController,
                decoration: InputDecoration(
                    hintText: S.of(context).webDAVUsername,
                    helperStyle:
                        const TextStyle(overflow: TextOverflow.visible),
                    filled: true,
                    border: const UnderlineInputBorder()),
              ),
            ),
            TextField(
              controller: _passwordEditController,
              decoration: InputDecoration(
                  hintText: S.of(context).webDAVPassword,
                  helperStyle: const TextStyle(overflow: TextOverflow.visible),
                  filled: true,
                  border: const UnderlineInputBorder()),
            )
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          onPressed: () => Navigator.of(context).pop(),
        ),
        FilledButton(
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
          onPressed: () async {
            var value = _urlEditController.text;
            if (value.isNotEmpty) {
              if (value.startsWith('http://') || value.startsWith('https://')) {
                var username = _userEditController.text;
                var password = _passwordEditController.text;
                var success =
                    await webDAVCubit.connect(value, username, password);
                if (success) {
                  await WebDAVHelper.saveUserinfo(value, username, password);
                  Navigator.of(context).pop(true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(S.of(context).webDAVConnectFail),
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(S.of(context).toastUrlSchemeError),
                  ),
                );
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(S.of(context).toastUrlEmpty),
                ),
              );
            }
          },
        ),
      ],
    ),
  );
}
