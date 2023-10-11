import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:get_storage/get_storage.dart';

part 'nsfw_blur_state.dart';

class NsfwBlurCubit extends Cubit<NsfwBlurState> {
  static const _nsfwBlurKey = "nsfw_blur_key";

  NsfwBlurCubit()
      : super(
            NsfwBlurState((GetStorage().read(_nsfwBlurKey) as double?) ?? 15));

  void change(double blur) {
    emit(NsfwBlurState(blur));
    GetStorage().write(_nsfwBlurKey, blur);
  }
}
