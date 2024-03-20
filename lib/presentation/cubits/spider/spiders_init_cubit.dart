import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pocket/domain/models/spider_model.dart';
import 'package:pocket/domain/repositories/spider_repository.dart';
import 'package:pocket/locator.dart';
import 'package:pocket/presentation/service/nsfw_service.dart';
import 'package:pocket/utils/constants/strings.dart';
import 'package:pocket/utils/logger.dart';

part 'spiders_init_state.dart';

class SpidersInitCubit extends Cubit<SpidersInitState> {
  final SpiderRepository _spiderRepository;

  SpidersInitCubit(this._spiderRepository) : super(SpidersInitInitial()) {
    _spiderRepository.spiderInitStream().listen((event) {
      switch (event.status) {
        case SpiderInitStatus.initializing:
          emit(SpidersInitInitial());
          break;
        case SpiderInitStatus.success:
          emit(SpidersInitSuccess());
          _loadNsfw();
          break;
        case SpiderInitStatus.error:
          logger.e(event.error);
          emit(SpidersInitFail(error: event.error));
          _loadNsfw();
          break;
      }
    }, onError: (e) {
      emit(SpidersInitFail(error: e));
    });
  }

  void _loadNsfw() {
    locator<NsfwService>().init(nsfwModel);
  }
}
