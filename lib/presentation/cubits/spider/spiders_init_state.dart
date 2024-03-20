part of 'spiders_init_cubit.dart';

abstract class SpidersInitState extends Equatable {
  final Object? error;

  const SpidersInitState({this.error});
}

class SpidersInitInitial extends SpidersInitState {
  @override
  List<Object> get props => [];
}

class SpidersInitSuccess extends SpidersInitState {
  @override
  List<Object> get props => [];
}

class SpidersInitFail extends SpidersInitState {
  const SpidersInitFail({super.error});

  @override
  List<Object> get props => [error ?? ''];
}
