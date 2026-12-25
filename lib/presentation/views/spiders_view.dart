// Copyright (c) 2023, Cage. https://github.com/achenglike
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

enum SpiderStatus {
  same,
  uninstall,
  needUpdate,
}
