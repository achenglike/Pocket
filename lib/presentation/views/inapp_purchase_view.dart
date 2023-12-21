
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:pocket/generated/l10n.dart';
import 'package:pocket/presentation/cubits/purchase/in_app_productions_cubit.dart';

class InappPurchaseView extends HookWidget {
  const InappPurchaseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    useEffect(() {
      BlocProvider.of<InAppProductionsCubit>(context).loadProductions();
      return null;
    }, []);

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
            var productions = (state as InAppProductionsList).productions.map((e) {
              return _productionItem(e);
            });


            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child:  Column(
                children: productions.toList(),
              ),
            );
          } else {
            return const SizedBox();
          }
        },
      ),
    );
  }

  TextButton _productionItem(ProductDetails details) {
    late String text;
    if (details is AppStoreProductDetails) {
      var priceLocale = details.skProduct.priceLocale;
      var subscriptionPeriod = details.skProduct.subscriptionPeriod;
      text = "${details.price}${details.currencySymbol}购买${details.id} 时限:${subscriptionPeriod?.numberOfUnits}${subscriptionPeriod?.unit}";
    } else {
      text = "${details.price}${details.currencySymbol}购买${details.id}";
    }
    return TextButton(
      onPressed: () {
        InAppPurchase.instance.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: details));
      },
      child: Text(text),
    );
  }
}