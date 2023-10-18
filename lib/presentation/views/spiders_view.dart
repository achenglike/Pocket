// Copyright (c) 2023, Cage. https://github.com/AGMAIL
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/spider/spiders_local_cubit.dart';
import 'package:pocket/presentation/cubits/spider/spiders_net_cubit.dart';
import 'package:pocket/presentation/cubits/spider/spiders_state.dart';
import 'package:pocket/presentation/widgets/spider_item_widget.dart';

class SpidersView extends HookWidget {
  const SpidersView({super.key});

  @override
  Widget build(BuildContext context) {
    final spidersNetCubit = BlocProvider.of<SpidersNetCubit>(context);
    final spidersLocalCubit = BlocProvider.of<SpidersLocalCubit>(context);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        spidersNetCubit.fetch();
        spidersLocalCubit.fetch();
      });
      return () => {};
    }, []);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.of(context).titleSpiders,
        ),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.settings_outline),
            onPressed: () async {
              var nowUrl = await spidersNetCubit.getSpiderSource();
              var url = await _spiderSourceSet(context, nowUrl);
              if (url != null) {
                await spidersNetCubit.updateSpiderSource(url);
                await spidersNetCubit.fetch();
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<SpidersLocalCubit, SpidersState>(
          builder: (_, localState) {
        return BlocBuilder<SpidersNetCubit, SpidersState>(
          builder: (_, netState) {
            switch (netState.runtimeType) {
              case SpidersInit:
                return const Center(child: CupertinoActivityIndicator());
              case SpidersFail:
                return GestureDetector(
                  onTap: () => spidersNetCubit.fetch(),
                  child: const Center(child: Icon(Ionicons.refresh)),
                );
              case SpidersValue:
                return _buildSpiders(
                  spidersLocalCubit,
                  netState.spiderScripts,
                  localState.spiderScripts,
                );
              default:
                return const SizedBox();
            }
          },
        );
      }),
    );
  }

  _buildSpiders(SpidersLocalCubit spidersLocalCubit, List<SpiderScript> net,
      List<SpiderScript> local) {
    // list convert to map key is e.id value is e.updateTime
    final saved = local.fold<Map<String, String>>({}, (map, e) {
      map[e.id] = e.updateTime;
      return map;
    });

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      itemCount: net.length,
      itemBuilder: (_, index) {
        final spiderScript = net[index];
        return SpiderItemWidget(
          script: spiderScript,
          status: _spiderState(spiderScript, saved),
          onDelete: (e) async {
            await spidersLocalCubit.delete(e);
          },
          onUpdate: (e) async {
            await spidersLocalCubit.update(e);
          },
          onInstall: (e) async {
            await spidersLocalCubit.install(e);
          },
        );
      },
    );
  }

  SpiderStatus _spiderState(
      SpiderScript spiderScript, Map<String, String> localDate) {
    if (localDate.containsKey(spiderScript.id)) {
      if (localDate[spiderScript.id] == spiderScript.updateTime) {
        return SpiderStatus.same;
      } else {
        return SpiderStatus.needUpdate;
      }
    } else {
      return SpiderStatus.uninstall;
    }
  }
}

Future<String?> _spiderSourceSet(BuildContext context, String hintUrl) {
  TextEditingController _controllerFilled = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(S.of(context).spiderStoreUrl),
      content: TextField(
        controller: _controllerFilled,
        decoration: InputDecoration(
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => _controllerFilled.clear(),
            ),
            hintText: S.of(context).spiderInputHint,
            helperText: hintUrl,
            helperStyle: const TextStyle(overflow: TextOverflow.visible),
            filled: true,
            border: const UnderlineInputBorder()),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          onPressed: () => Navigator.of(context).pop(),
        ),
        FilledButton(
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
          onPressed: () {
            var value = _controllerFilled.text;
            if (value.isNotEmpty) {
              if (value.startsWith('http://') || value.startsWith('https://')) {
                Navigator.of(context).pop(_controllerFilled.text);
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

enum SpiderStatus {
  same,
  uninstall,
  needUpdate,
}
