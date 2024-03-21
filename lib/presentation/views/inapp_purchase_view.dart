import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:oktoast/oktoast.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/locator.dart';
import 'package:pocket/presentation/cubits/purchase/in_app_purchase_cubit.dart';
import 'package:pocket/presentation/service/purchase_service.dart';
import 'package:pocket/utils/logger.dart';

class InappPurchaseView extends HookWidget {
  const InappPurchaseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ordering = useState(false);
    return Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).titlePurchase,),
        ),
        body: Stack(
          children: [
            BlocBuilder<InAppPurchaseCubit, InAppPurchaseState>(
              builder: (context, state) {
                switch (state.runtimeType) {
                  case InAppPurchaseLoading:
                    return const Center(child: CupertinoActivityIndicator());
                  case InAppPurchaseError:
                    return GestureDetector(
                      onTap: () => BlocProvider.of<InAppPurchaseCubit>(context).refresh(),
                      child: const Center(child: Icon(Ionicons.refresh)),
                    );
                  case InAppPurchaseResult:
                    return Column(
                      children: (state as InAppPurchaseResult).products
                          .map((e) => _productionItem(e, ordering, context))
                          .toList(),
                    );
                  default:
                    return const SizedBox();
                }
              },
            ),
            if (ordering.value) // 如果 ordering 为 true，则显示加载中的遮罩层
              Container(
                color: Colors.black.withOpacity(0.5), // 半透明黑色背景
                child: const Center(
                  child: CupertinoActivityIndicator(), // 加载中指示器
                ),
              ),
          ],
        ),
    );
  }

  TextButton _productionItem(Map detail, ValueNotifier<bool> ordering, BuildContext context) {
    return TextButton(
      onPressed: () async {
        ordering.value = true;
        try {
          bool success = await locator<PurchaseService>().orderProduct(detail['id']);
          if (success) {
            showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text(S.of(context).paySuccess),
                    content: Text(detail['name']),
                    actions: [
                      TextButton(
                        onPressed: () {
                          context.go("/");
                        },
                        child: Text(MaterialLocalizations.of(context).okButtonLabel),
                      ),
                    ],
                  );
                });
          } else {
            showToast(S.of(context).toastOperateFail);
          }
        } catch (e) {
          logger.e(e);
          showToast(S.of(context).toastOperateFail);
        } finally {
          ordering.value = false;
        }

      },
      child: Text(jsonEncode(detail)),
    );
  }
}
