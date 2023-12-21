part of 'in_app_productions_cubit.dart';

abstract class InAppProductionsState extends Equatable {
  final List<ProductDetails> productions;

  const InAppProductionsState({
    this.productions = const [],
  });

  @override
  List<Object?> get props => [productions];
}

class InAppProductionsInitial extends InAppProductionsState {
  const InAppProductionsInitial();
}

class InAppProductionsError extends InAppProductionsState {
  final IAPError error;
  const InAppProductionsError(this.error);
  @override
  List<Object?> get props => [error];

}

class InAppProductionsList extends InAppProductionsState {
  const InAppProductionsList({super.productions});
}
