// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:isolate';

import 'package:image/image.dart' as img;
import 'package:pocket/utils/logger.dart';
import 'package:pocket/utils/nsfw/nsfw.dart';
import 'package:pocket/utils/nsfw/nsfw_result.dart';

class NsfwIsolate {
  final String nsfwModelPath;
  late Future<SendPort> _sendPort;
  late Future<Isolate> _isolate;

  NsfwIsolate(this.nsfwModelPath) {
    final completer = Completer<SendPort>();
    final ReceivePort receivePort = ReceivePort();
    receivePort.listen((message) {
      if (message is SendPort) {
        message.send({
          #type: #client_model_path,
          #path: nsfwModelPath,
        });
        if (!completer.isCompleted) {
          completer.complete(message);
        }
      } else {
        logger.w("nsfw client receive unsupported message:$message");
      }
    }, onDone: () {
      if (!completer.isCompleted) {
        completer.completeError(Exception('isolate close'));
      }
    });
    _isolate = Isolate.spawn(_entryPoint, receivePort.sendPort);
    _sendPort = completer.future;
  }

  void _entryPoint(SendPort sendPort) {
    late Nsfw nsfw;
    ReceivePort receivePort = ReceivePort();
    receivePort.listen((message) {
      switch (message[#type]) {
        case #client_model_path:
          nsfw = Nsfw(message[#path]);
          break;
        case #client_img_path:
          img.decodeImageFile(message[#path]).then((image) {
            var score = image == null ? null : nsfw.predict(image);
            message[#port].send({
              #type: #server_nsfw_score,
              #sfw: score?.sfw,
              #nsfw: score?.nsfw,
            });
          }).onError((error, stackTrace) {
            print(error);
            print(stackTrace);
            message[#port].send({
              #type: #server_nsfw_score,
              #sfw: null,
              #nsfw: null,
            });
          });
          break;
        default:
          print("nsfw server receive unsupported message:$message");
          break;
      }
    });
    sendPort.send(receivePort.sendPort);
  }

  Future<NsfwResult?> sfw(String imgPath) async {
    var nsfwSendPort = await _sendPort;
    final evaluatePort = ReceivePort();
    nsfwSendPort.send({
      #type: #client_img_path,
      #path: imgPath,
      #port: evaluatePort.sendPort,
    });
    final message = await evaluatePort.first;
    evaluatePort.close();
    if (message[#type] == #server_nsfw_score) {
      var sfw = message[#sfw] as double?;
      var nsfw = message[#nsfw] as double?;
      logger.d("sfw:$sfw, nsfw:$nsfw, path:$imgPath");
      return sfw == null || nsfw == null ? null : NsfwResult(sfw, nsfw);
    } else {
      logger.d("sfw:null, nsfw:null, path:$imgPath");
      return null;
    }
  }

  Future<void> killIsolate() async {
    return (await _isolate).kill();
  }
}
