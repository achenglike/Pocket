import 'package:equatable/equatable.dart';

import '../../../domain/models/spider_model.dart';

abstract class SpidersState extends Equatable {
  final List<SpiderScript> spiderScripts;
  final Exception? error;

  const SpidersState({this.spiderScripts = const [], this.error});

  @override
  List<Object> get props => [spiderScripts];
}

class SpidersInit extends SpidersState {
  const SpidersInit() : super();
}

class SpidersValue extends SpidersState {
  const SpidersValue({super.spiderScripts});
}

class SpidersFail extends SpidersState {
  const SpidersFail({super.error});
}
