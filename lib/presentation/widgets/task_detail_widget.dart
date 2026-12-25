// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:intl/intl.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:ffmpeg_kit_flutter/ffprobe_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:image_size_getter/file_input.dart';
import 'package:image_size_getter/image_size_getter.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:pocket/config/routes.dart';
import 'package:pocket/utils/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/task_model.dart' as task_model;
import '../../utils/html.dart';

// html view
class TaskDetailHtmlWidget extends HookWidget {
  final task_model.Task task;

  const TaskDetailHtmlWidget(this.task, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var progressState = useState(0.0);
    return Container(
      height: double.infinity,
      alignment: Alignment.center,
      child: Stack(
        children: [
          Opacity(// opacity for fix black splash
            opacity: progressState.value < 0.5 ? 0 : 1,
            child: InAppWebView(
              initialData: InAppWebViewInitialData(
                  data: _wrapHtml(_insertTitle(_fixMediaUrl()))),
              initialOptions: InAppWebViewGroupOptions(
                  crossPlatform:
                      InAppWebViewOptions(transparentBackground: true)),
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                var uri = navigationAction.request.url!;

                if (![
                  "http",
                  "https",
                  "file",
                  "chrome",
                  "data",
                  "javascript",
                  "about"
                ].contains(uri.scheme)) {
                  if (await canLaunchUrl(uri)) {
                    // Launch the App
                    await launchUrl(
                      uri,
                    );
                    // and cancel the request
                    return NavigationActionPolicy.CANCEL;
                  }
                }
                return NavigationActionPolicy.ALLOW;
              },
              onLoadError: (controller, url, code, message) {
                logger.e("$url get error code:$code, message:$message");
              },
              onProgressChanged: (controller, progress) {
                progressState.value = progress / 100;
              },
              onConsoleMessage: (controller, consoleMessage) {
                logger.d(consoleMessage);
              },
            ),
          ),
          progressState.value < 1.0
              ? LinearProgressIndicator(value: progressState.value)
              : Container(),
        ],
      ),
    );
  }

  String _wrapHtml(String body) {
    return """
    <html>
      <head>
          <meta name="viewport" content="width=device-width,initial-scale=1.0,maximum-scale=1.0,user-scalable=0,viewport-fit=cover">
          <style>
            body {
              width: 100%;
              margin: 0 auto 0 auto;
              padding-top: calc(40px + 20px + env(safe-area-inset-top));
              padding-bottom: env(safe-area-inset-bottom);
            }
            p,
            span {
              word-break: break-all !important;
            }
            #js_content {
              margin-left: auto;
              margin-right: auto;
              height: auto !important;
            }
          </style>
      </head>
      $body
    </html>
    """;
  }
  String _insertTitle(String content) {
    var title = task.title;
    var titleHtml =
        "<h2 style='text-align: center;'>$title</h2>";
    var index = content.indexOf("<body>");
    if (index > 0) {
      return content.replaceRange(index + 6, index + 6, titleHtml);
    }
    return content;
  }

  String _fixMediaUrl() {
    var content = task.content;
    for (var element in [...task.images]) {
      var name = getFileNameFromUrl(element.url);
      content = content.replaceAll("./$name", base64Image(element.url));
    }
    for (var element in [...task.videos]) {
      // todo if file is too big, should not use base64
      final bytes = File(element.url).readAsBytesSync();
      var name = getFileNameFromUrl(element.url);
      content = content.replaceAll("./$name", "data:video/mp4;base64," + base64Encode(bytes));
    }
    return content;
  }
}

class TaskDetailHtmlWidgetX extends HookWidget {
  final task_model.Task task;

  const TaskDetailHtmlWidgetX(this.task, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      alignment: Alignment.center,
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).viewPadding.top, 16, 16),
      child: SingleChildScrollView(
        child: HtmlWidget(
          _insertTitle(_fixMediaUrl()),
          textStyle: Theme.of(context).textTheme.bodyMedium,
          onTapImage: (metadata) => previewPhoto(
              context, metadata.sources.map((e) => e.url).toList(), 0),
          onTapUrl: (url) => openUrl(url),
        ),
      ),
    );
  }

  String _insertTitle(String content) {
    var title = task.title;
    var titleHtml =
        "<h2 style='padding-top: 40px; text-align: center;'>$title</h2>";
    var index = content.indexOf("<body>");
    if (index > 0) {
      return content.replaceRange(index + 6, index + 6, titleHtml);
    }
    return content;
  }

  String _fixMediaUrl() {
    var content = task.content;
    for (var element in [...task.images, ...task.videos]) {
      var name = getFileNameFromUrl(element.url);
      content = content.replaceAll("./$name", File(element.url).uri.toString());
    }
    return content;
  }
}

Widget _positionedTitleAndContent(String title, TextStyle? titleStyle,
    String content, TextStyle? contentStyle) {
  return Positioned(
    bottom: 0,
    left: 0,
    right: 0,
    child: Padding(
      padding: const EdgeInsets.only(left: 16, top: 8, right: 16, bottom: 24),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: titleStyle,
              ),
            ),
          ),
          if (content.isNotEmpty && content != title)
            Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: SingleChildScrollView(
                      child: HtmlWidget(
                        content,
                        textStyle: contentStyle,
                        customStylesBuilder: (element) {
                          if (element.localName == "img") {
                            return {
                              "width": "14px",
                              "height": "14px",
                            };
                          }
                          return null;
                        },
                      ),
                    )))
        ],
      ),
    ),
  );
}

Padding _largeContent(BuildContext context, task_model.Task task) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              task.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        if (task.content != task.title)
          Align(
            alignment: Alignment.centerLeft,
            child: HtmlWidget(
              task.content,
              textStyle: Theme.of(context).textTheme.bodyMedium,
              customStylesBuilder: (element) {
                if (element.localName == "img") {
                  return {
                    "width": "14px",
                    "height": "14px",
                  };
                }
                return null;
              },
            ),
          )
      ],
    ),
  );
}

Widget _swiper(task_model.Task task, VideoController controller, Player player, ValueNotifier<String> mediaNow) {
  return Swiper(
    loop: false,
    itemBuilder: (context, index) {
      var media = task.medias[index];
      return Align(
          alignment: Alignment.center,
          child: media.type == task_model.ContentMainType.video
              ? Video(controller: controller)
              : (media.type == task_model.ContentMainType.image
              ? GestureDetector(
            onTap: () {
              var imgIndex = task.images.indexWhere(
                      (element) => element == media);
              previewPhoto(
                  context,
                  task.images.map((e) => e.url).toList(),
                  imgIndex);
            },
            child: Image.file(
              File(media.url),
              fit: BoxFit.fitWidth,
            ),
          )
              : const SizedBox()));
    },
    indicatorLayout: PageIndicatorLayout.COLOR,
    itemCount: task.medias.length,
    pagination: const SwiperPagination(
        builder: DotSwiperPaginationBuilder(
            size: 6, activeSize: 6, color: Colors.grey)),
    onIndexChanged: (index) {
      var selected = task.medias[index];
      if (selected.type == task_model.ContentMainType.video) {
        if (mediaNow.value == selected.url) {
          player.play();
        } else {
          player.open(Media(selected.url));
          mediaNow.value = selected.url;
        }
      } else {
        player.pause();
      }
    },
  );
}

Widget _singleImg(BuildContext context, file) {
  return GestureDetector(
    onTap: () => previewPhoto(
        context, [file], 0),
    child: Image.file(
      File(file),
      fit: BoxFit.fitWidth,
    ),
  );
}

extension _TypeEasyUse on task_model.Task {
  List<task_model.Media> get images => medias
      .where(
          (element) => element.contentMainType == task_model.ContentMainType.image.value)
      .toList();

  List<task_model.Media> get videos => medias
      .where(
          (element) => element.contentMainType == task_model.ContentMainType.video.value)
      .toList();
}

mixin _MediaInfo {
  bool containsVideo(task_model.Task task) {
    return task.medias.any((element) => element.type == task_model.ContentMainType.video);
  }
  
  int mediaSize(task_model.Task task) {
    return task.medias.length;
  }

  bool largeContent(task_model.Task task) {
    return Bidi.stripHtmlIfNeeded(task.content).trim().length > 80;
  }
  
  Future<double> maxRatio(task_model.Task task) async {
    double ratio = 0;
    await Future.forEach<task_model.Media>(task.medias, (e) async {
      if (e.type == task_model.ContentMainType.video) {
        var session = await FFprobeKit.getMediaInformation(e.url);
        var videoStream = session.getMediaInformation()?.getStreams().firstWhere((stream) => "video" == stream.getType());
        var videoWidth = videoStream?.getWidth();
        if (videoWidth != null && videoWidth > 0) {
          ratio = max(ratio, videoStream!.getHeight()! / videoWidth);
          logger.i("video: $ratio");
        }
      } else if (e.type == task_model.ContentMainType.image) {
        var size = ImageSizeGetter.getSize(FileInput(File(e.url)));
        if (size.width > 0) {
          ratio = max(ratio, size.height / size.width);
          logger.i("image: $ratio");
        }
      }
    });
    return ratio;
  }
  
  Player usePlayer() {
    return useMemoized(() {
      MediaKit.ensureInitialized();
      return Player();
    }, []);
  }

  VideoController useVideoController(Player player) {
    return useMemoized(() => VideoController(player), [player]);
  }
}

class DetailWidget extends HookWidget with _MediaInfo{
  final task_model.Task task;

  const DetailWidget(
      this.task, {
        Key? key,
      }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final player = usePlayer();
    final videoNow = useState("");
    final controller = useVideoController(player);
    final mediaWidth = useState(MediaQuery.of(context).size.width);
    final mediaHeight = useState(mediaWidth.value);

    useEffect(() {
      maxRatio(task).then((ratio) {
        mediaHeight.value = ratio <= 0 ? mediaWidth.value : ratio * mediaWidth.value;
      });

      if (task.medias.isNotEmpty) {
        var firstMedia = task.medias.first;
        if (firstMedia.type == task_model.ContentMainType.video) {
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            player.open(Media(firstMedia.url));
          });
          videoNow.value = firstMedia.url;
        }
      }
      return () {
        player.dispose();
      };
    }, []);
    
    if (largeContent(task)) {
      // single
      return SingleChildScrollView(
        child: Column(
          children: [
            if (task.medias.length > 1)
              ConstrainedBox(
                constraints: BoxConstraints.expand(height: mediaHeight.value),
                child: _swiper(task, controller, player, videoNow),
              ),
            if (task.medias.isEmpty)
              SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight,),
            if (task.medias.length == 1 && task.medias[0].type == task_model.ContentMainType.image)
              _singleImg(context, task.medias[0].url),
            if (task.medias.length == 1 && task.medias[0].type == task_model.ContentMainType.video)
              SizedBox(
                width: mediaWidth.value,
                height: mediaHeight.value,
                child: Video(controller: controller),
              ),
            _largeContent(context, task),
          ],
        ),
      );
    } else {
      // stack
      return Container(
        color: Colors.black,
        child: Stack(
          children: [
            if (task.medias.length > 1)
              Positioned(
                top: 0,
                left: 0,
                bottom: 0,
                right: 0,
                child: Center(
                  child: _swiper(task, controller, player, videoNow),
                ),
              ),
            if (task.medias.length == 1 && task.medias[0].type == task_model.ContentMainType.image)
              Positioned(
                top: 0,
                left: 0,
                bottom: 0,
                right: 0,
                child: Center(
                  child: _singleImg(context, task.medias[0].url),
                ),
              ),
            if (task.medias.length == 1 && task.medias[0].type == task_model.ContentMainType.video)
              Positioned(
                top: 0,
                left: 0,
                bottom: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    child: Video(controller: controller),
                  ),
                ),
              ),
            _positionedTitleAndContent(
                task.title,
                Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white, shadows: [
                  const Shadow(
                      offset: Offset(1.0, 1.0),
                      blurRadius: 1.0,
                      color: Colors.black45)
                ]),
                task.content,
                Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.white, shadows: [
                  const Shadow(
                      offset: Offset(1.0, 1.0),
                      blurRadius: 1.0,
                      color: Colors.black45)
                ])),
          ],
        ),
      );
    }
  }
}