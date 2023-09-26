import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/nsfw/nsfw.dart';
import 'package:image/image.dart' as img;
import 'package:pocket/utils/nsfw/nsfw_result.dart';

typedef ModelDownProgress = void Function(int count, int total);

class NsfwService {
  final _dio = Dio();
  final String tfliteFolderName = "tflite_model";
  final String nsfwModelName = "nsfw.tflite";
  late Directory tfliteFolder;
  Nsfw? _nsfwCore;

  NsfwService();

  init(String url) async {
    var appDir = await getApplicationSupportDirectory();
    tfliteFolder =
        Directory(appDir.path + Platform.pathSeparator + tfliteFolderName);
    if (!tfliteFolder.existsSync()) {
      tfliteFolder.createSync(recursive: true);
    }
    if (!File(_modelPath).existsSync()) {
      logger.e("nsfw service init: $url");
      downloadModel(url, (count, total) {
        logger.i("${count * 100 / max(total, 1)} / 100 $url");
      });
    }

  }

  Future<void> downloadModel(String url, ModelDownProgress progress) async {
    await _dio.download(url, _modelPath, onReceiveProgress: progress);
  }

  String get _modelPath =>
      tfliteFolder.path + Platform.pathSeparator + nsfwModelName;

  bool get download => File(_modelPath).existsSync();

  Future<bool> sfw(String imagePath) async {
    return true;
    if (download) {
      _nsfwCore ??= Nsfw(_modelPath);
      var image = await img.decodeImageFile(imagePath);
      image == null ? true : _nsfwCore!.predict(image).isSfw;
    } else {
      logger.w("nsfw model was not download");
      return true;
    }
    return true;
  }
}

extension _SfwJudge on NsfwResult {
  bool get isSfw => nsfw < 0.5 && sfw > 0.5;
}
