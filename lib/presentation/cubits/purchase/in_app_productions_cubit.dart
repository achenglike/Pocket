import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

part 'in_app_productions_state.dart';

class InAppProductionsCubit extends Cubit<InAppProductionsState> {
  final Set<String> _kIds = <String>{'product1', 'product2'};

  InAppProductionsCubit() : super(const InAppProductionsInitial());

  void loadProductions() {
    emit(const InAppProductionsInitial());
    InAppPurchase.instance.queryProductDetails(_kIds).then((response) {
      if (response.error != null) {
        emit(InAppProductionsError(response.error!));
      } else if (response.productDetails.isEmpty) {
        emit(InAppProductionsError(IAPError(
            source: 'queryProductDetails',
            code: 'no_products',
            message: 'No products found for the given identifiers.')));
      } else {
        emit(InAppProductionsList(productions: response.productDetails));
      }
    });
  }
}
