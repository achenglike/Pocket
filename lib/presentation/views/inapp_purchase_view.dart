import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:ionicons/ionicons.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/purchase/in_app_purchase_cubit.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/purchase/platform_ios_channel.dart';

class InappPurchaseView extends HookWidget {
  const InappPurchaseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final retryCount = useState(0); // used if you want to refresh the future
    final myFuture = useMemoized(() {
      return BlocProvider.of<InAppPurchaseCubit>(context)
          .fetchProductions()
          .then((value) {
        if (value.error != null) {
          throw Exception("${value.error?.code} ${value.error?.message}");
        } else if (value.productDetails.isEmpty) {
          throw Exception("No products found for the given identifiers.");
        } else {
          return value.productDetails;
        }
      });
    }, [retryCount]);
    final snapshot = useFuture(myFuture);

    return Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).titlePurchase,),
          actions: [
            IconButton(onPressed: () => IOSPurchaseHelper.startPurchase("com.imooc.testflutter.product2"), icon: const Icon(Icons.search))
          ],
        ),
        body: BlocBuilder<InAppPurchaseCubit, InAppPurchaseState>(
            builder: (context, state) {
          if (state is InAppPurchaseResult) {
            _showSubscribeDialog(state, context);
          }
          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                bottom: 0,
                right: 0,
                child: Center(
                  child: snapshot.hasData
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Column(
                            children: (snapshot.data ?? [])
                                .map((e) => _productionItem(e))
                                .toList(),
                          ),
                        )
                      : (snapshot.hasError
                          ? GestureDetector(
                              onTap: () => retryCount.value++,
                              child:
                                  const Center(child: Icon(Ionicons.refresh)),
                            )
                          : const Center(child: CupertinoActivityIndicator())),
                ),
              ),
              if (state is InAppPurchaseLoading)
                const Positioned(
                  top: 0,
                  left: 0,
                  bottom: 0,
                  right: 0,
                  child: Center(
                    child: Center(child: CupertinoActivityIndicator())
                  ),
                )
            ],
          );
        }));
  }

  void _showSubscribeDialog(InAppPurchaseResult state, BuildContext context) {
    late String periodUnit;
    switch (state.periodUnit) {
      case PeriodUnit.day:
        periodUnit = S.of(context).timeDay;
        break;
      case PeriodUnit.week:
        periodUnit = S.of(context).timeWeek;
        break;
      case PeriodUnit.month:
        periodUnit = S.of(context).timeMonth;
        break;
      case PeriodUnit.year:
        periodUnit = S.of(context).timeYear;
    }
    var desc = S.of(context).payDescFmt(
        DateTime.parse(state.purchaseTime).toLocal().toString(),
        state.periodNum,
        periodUnit);
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(S.of(context).paySuccess),
            content: Text(desc),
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
  }

  TextButton _productionItem(ProductDetails details) {
    late String text;
    if (details is AppStoreProductDetails) {
      var priceLocale = details.skProduct.priceLocale;
      var subscriptionPeriod = details.skProduct.subscriptionPeriod;
      // todo 根据details.id拉取商品的封面介绍等信息
      text =
          "${details.price}${details.currencySymbol}购买${details.id} 时限:${subscriptionPeriod?.numberOfUnits} unit: ${subscriptionPeriod?.unit}";
    } else {
      text = "${details.price}${details.currencySymbol}购买${details.id}";
    }
    return TextButton(
      onPressed: () {
        InAppPurchase.instance.buyNonConsumable(
            purchaseParam: PurchaseParam(productDetails: details));
      },
      child: Text(text),
    );
  }
}
