
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/purchase/in_app_productions_cubit.dart';

class InappPurchaseView extends HookWidget {
  const InappPurchaseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
            S.of(context).titlePurchase,
          )),
      body: BlocBuilder<InAppProductionsCubit, InAppProductionsState>(
        builder: (_, state) {
          if (state.runtimeType == InAppProductionsInitial) {
            return const Center(child: CupertinoActivityIndicator());
          } else if (state.runtimeType == InAppProductionsError) {
            return Center(
              child: Text(S.of(context).pagePageStateFail),
            );
          } else if (state.runtimeType == InAppProductionsList) {
            var text = (state as InAppProductionsList).productions.map((product) {
              product.title;
            }).join();
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child:  Text(text),
            );
          } else {
            return const SizedBox();
          }
        },
      ),
    );
  }
}