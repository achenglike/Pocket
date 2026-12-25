// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart';
import 'package:pocket/utils/logger.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:tuple/tuple.dart';

import 'nsfw_result.dart';

class Nsfw {
  final String _modelPath;

  late Interpreter _interpreter;
  late List<int> _inputShape;
  late List<int> _outputShape;

  late ByteData _resultBD;

  late TfLiteType _inputType;
  late TfLiteType _outputType;

  Nsfw(this._modelPath) {
    _interpreter = Interpreter.fromFile(File(_modelPath));
    _inputShape = _interpreter.getInputTensor(0).shape;
    _outputShape = _interpreter.getOutputTensor(0).shape;
    _inputType = _interpreter.getInputTensor(0).type;
    _outputType = _interpreter.getOutputTensor(0).type;
    _resultBD = _createByteData(_outputShape, _outputType);
  }

  NsfwResult predict(Image image) {
    Image copyImage = image.clone();
    _interpreter.run(_imageToByteData(copyImage, _inputShape, _inputType).buffer, _resultBD.buffer);
    return _parseResult(_resultBD);
  }

  void close() {
    _interpreter.close();
  }

  NsfwResult _parseResult(ByteData byteData) {
    var typeSize = _typeSize(_outputType);
    return NsfwResult(byteData.getFloat32(0, Endian.little), byteData.getFloat32(1 * typeSize, Endian.little));
  }

  ///  1 resize to 256
  ///  2 crop to _inputShape[1], _inputShape[2]
  ///  3 move image channels to outermost
  ///  4 subtract the dataset-mean value in each channel 104, 117, 123
  ///  5 rescale from [0, 1] to [0, 255]
  ///  6 swap channels from RGB to BGR
  ByteData _imageToByteData(Image image, List<int> inputShape, TfLiteType inputType) {
    var resize256 = copyResize(
      image,
      width: 256,
      height: 256,
      interpolation: Interpolation.linear,
    );
    var inputHeight = inputShape[1];
    var inputWidth = inputShape[2];
    var corpShape = _offsetCopy(resize256, inputHeight, inputWidth, max((256 - inputWidth) / 2, 0).toInt(), max((256 - inputHeight) / 2, 0).toInt());
    return _normalizeToBGR(corpShape, inputShape, inputType);
  }

  ByteData _normalizeToBGR(Image image, List<int> inputShape, TfLiteType inputType) {
    final List<double> vggMean = [103.939, 116.779, 123.68];

    List<int> intValues = image.data?.getBytes(order: ChannelOrder.bgr) ?? []; // 8uint
    // List<int> intValues = image.data; // 32uint
    int flatSize = _computeFlatSize(inputShape);
    List<double> floatArr = List.filled(flatSize, 0.0);
    for (int i = 0, j = 0; i < intValues.length; i += 3) {
      // blue
      floatArr[j++] = (intValues[i].toDouble() - vggMean[0]);
      // green
      floatArr[j++] = (intValues[i + 1].toDouble() - vggMean[1]);
      // red
      floatArr[j++] = (intValues[i + 2].toDouble() - vggMean[2]);
    }
    var typeSize = _typeSize(inputType);
    var byteData = ByteData(flatSize * typeSize);
    for (int i = 0; i < floatArr.length; i++) {
      byteData.setFloat32(i * typeSize, floatArr[i],  Endian.little);
    }
    return byteData;
  }
}

Image _offsetCopy(Image input, int targetHeight, int targetWidth,
    int cropLeft, int cropTop) {
  int srcL;
  int srcR;
  int srcT;
  int srcB;
  int dstL;
  int dstR;
  int dstT;
  int dstB;
  int w = input.width;
  int h = input.height;
  int? cropWidthCustomPosition = cropLeft;
  int? cropHeightCustomPosition = cropTop;

  if (targetWidth > w) {
    // padding
    srcL = 0;
    srcR = w;
    dstL = (targetWidth - w) ~/ 2;
    dstR = dstL + w;
  } else {
    // cropping
    dstL = 0;
    dstR = targetWidth;
    // custom crop position. First item of the tuple represent the desired position for left position
    // and the second item the right position
    Tuple2<int, int> cropPos =
    _computeCropPosition(targetWidth, w, cropWidthCustomPosition);
    srcL = cropPos.item1;
    srcR = cropPos.item2;
  }
  if (targetHeight > h) {
    // padding
    srcT = 0;
    srcB = h;
    dstT = (targetHeight - h) ~/ 2;
    dstB = dstT + h;
  } else {
    // cropping
    dstT = 0;
    dstB = targetHeight;
    // custom crop position. First item of the tuple represent the desired position for top position
    // and the second item the bottom position
    Tuple2<int, int> cropPos =
    _computeCropPosition(targetHeight, h, cropHeightCustomPosition);
    srcT = cropPos.item1;
    srcB = cropPos.item2;
  }

  var output = Image(width: targetWidth, height: targetHeight);
  Image resized = _drawImage(output, input,
      dstX: dstL,
      dstY: dstT,
      dstH: dstB - dstT,
      dstW: dstR - dstL,
      srcX: srcL,
      srcY: srcT,
      srcH: srcB - srcT,
      srcW: srcR - srcL);
  return resized;
}

Tuple2<int, int> _computeCropPosition(int targetSize, int imageSize,
    [int? cropPosition]) {
  int srcLT;
  int srcRB;

  if (cropPosition != null) {
    srcLT = cropPosition; // custom crop
  } else {
    srcLT = (imageSize - targetSize) ~/ 2; // centered crop
  }
  srcRB = srcLT + targetSize;

  return Tuple2<int, int>(srcLT, srcRB);
}

Image _drawImage(Image dst, Image src,
    {int? dstX,
      int? dstY,
      int? dstW,
      int? dstH,
      int? srcX,
      int? srcY,
      int? srcW,
      int? srcH,
      bool blend = false}) {
  dstX ??= 0;
  dstY ??= 0;
  srcX ??= 0;
  srcY ??= 0;
  srcW ??= src.width;
  srcH ??= src.height;
  dstW ??= (dst.width < src.width) ? dstW = dst.width : src.width;
  dstH ??= (dst.height < src.height) ? dst.height : src.height;

  for (var y = 0; y < dstH; ++y) {
    for (var x = 0; x < dstW; ++x) {
      var stepX = (x * (srcW / dstW)).toInt();
      var stepY = (y * (srcH / dstH)).toInt();

      final srcPixel = src.getPixel(srcX + stepX, srcY + stepY);
      if (blend) {
        drawPixel(dst, dstX + x, dstY + y, srcPixel);
      } else {
        dst.setPixel(dstX + x, dstY + y, srcPixel);
      }
    }
  }

  return dst;
}

ByteData _createByteData(List<int> shape, TfLiteType outputType) {
  return ByteData(_computeFlatSize(shape) * _typeSize(outputType));
}

int _typeSize(TfLiteType type) {
  var typeSize = 1;
  switch(type) {
    case TfLiteType.int8:
    case TfLiteType.uint8:
    case TfLiteType.bool:
      typeSize = 1;
      break;
    case TfLiteType.int16:
    case TfLiteType.float16:
      typeSize = 2;
      break;
    case TfLiteType.int32:
    case TfLiteType.float32:
      typeSize = 4;
      break;
    case TfLiteType.int64:
    case TfLiteType.complex64:
      typeSize = 8;
      break;
    default:
      throw ArgumentError(
          'does not support data type:" +$type');
  }
  return typeSize;
}

int _computeFlatSize(List<int> shape) {
  int prod = 1;
  for (int s in shape) {
    prod = prod * s;
  }
  return prod;
}
