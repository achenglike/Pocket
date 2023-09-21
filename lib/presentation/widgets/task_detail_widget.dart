import 'dart:io';
import 'dart:math';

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

import '../../domain/models/task_model.dart' as task_model;
import '../../utils/html.dart';

// video view
class TaskDetailVideoWidget extends HookWidget {
  final task_model.Task task;

  const TaskDetailVideoWidget(this.task, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final player = usePlayer();
    final controller = useVideoController(player);
    final videoWidth = useState(MediaQuery.of(context).size.width);
    final videoHeight = useState(MediaQuery.of(context).size.height);

    useEffect(() {
      listener() {
        var rect = controller.rect.value;
        if (rect != null) {
          _resetVideoSize(rect, context, videoHeight, videoWidth);
        }
      }

      controller.rect.addListener(listener);
      player.open(Media(task.videos.first.url));
      return () {
        controller.rect.removeListener(listener);
        player.dispose();
      };
    }, []);

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            bottom: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: videoWidth.value,
                height: videoHeight.value,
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
                    offset: Offset(1.0, 1.0), // 阴影偏移
                    blurRadius: 1.0, // 模糊半径
                    color: Colors.black45)
              ]),
              task.content,
              Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white, shadows: [
                const Shadow(
                    offset: Offset(1.0, 1.0), // 阴影偏移
                    blurRadius: 1.0, // 模糊半径
                    color: Colors.black45)
              ])),
        ],
      ),
    );
  }

  void _resetVideoSize(Rect rect, BuildContext context,
      ValueNotifier<double> videoHeight, ValueNotifier<double> videoWidth) {
    var width = rect.width;
    var height = rect.height;
    if (width > 0 && height > 0) {
      var aspectRatio = width / height;
      var screenRatio = MediaQuery.of(context).size.width /
          MediaQuery.of(context).size.height;
      // center in screen, keep aspect ratio
      if (aspectRatio > screenRatio) {
        width = MediaQuery.of(context).size.width;
        height = width / aspectRatio;
      } else {
        height = MediaQuery.of(context).size.height;
        width = height * aspectRatio;
      }
      videoHeight.value = height;
      videoWidth.value = width;
    }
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

// html view
class TaskDetailHtmlWidget extends HookWidget {
  final task_model.Task task;

  const TaskDetailHtmlWidget(this.task, {Key? key}) : super(key: key);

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

// full image view
class TaskDetailFullImageWidget extends HookWidget {
  final task_model.Task task;

  const TaskDetailFullImageWidget(
    this.task, {
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          if (task.images.length == 1)
            Positioned(
              top: 0,
              left: 0,
              bottom: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () => previewPhoto(
                      context, task.images.map((e) => e.url).toList(), 0),
                  child: Image.file(
                    File(task.images.first.url),
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
            ),
          if (task.images.length > 1)
            Positioned(
              top: 0,
              left: 0,
              bottom: 0,
              right: 0,
              child: Swiper(
                loop: false,
                itemBuilder: (context, index) {
                  final image = task.images[index];
                  return Center(
                    child: GestureDetector(
                      onTap: () => previewPhoto(context,
                          task.images.map((e) => e.url).toList(), index),
                      child: Image.file(
                        File(image.url),
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  );
                },
                indicatorLayout: PageIndicatorLayout.COLOR,
                itemCount: task.images.length,
                pagination: const SwiperPagination(
                    builder: DotSwiperPaginationBuilder(
                        size: 6, activeSize: 6, color: Colors.grey)),
              ),
            ),
          _positionedTitleAndContent(
              task.title,
              Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Colors.white, shadows: [
                const Shadow(
                    offset: Offset(1.0, 1.0), // 阴影偏移
                    blurRadius: 1.0, // 模糊半径
                    color: Colors.black45)
              ]),
              task.content,
              Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white, shadows: [
                const Shadow(
                    offset: Offset(1.0, 1.0), // 阴影偏移
                    blurRadius: 1.0, // 模糊半径
                    color: Colors.black45)
              ])),
        ],
      ),
    );
  }
}

// mixed video and image view
class TaskDetailMixedWidget extends HookWidget {
  final task_model.Task task;

  const TaskDetailMixedWidget(this.task, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final player = usePlayer();
    final mediaNow = useState("");
    final controller = useVideoController(player);
    final videoWidth = useState(MediaQuery.of(context).size.width);
    final videoHeight = useState(MediaQuery.of(context).size.height);

    useEffect(() {
      listener() {
        var rect = controller.rect.value;
        if (rect != null) {
          _resetVideoSize(rect, context, videoHeight, videoWidth);
        }
      }

      controller.rect.addListener(listener);
      var firstMedia = task.medias.first;
      if (firstMedia.type == task_model.ContentMainType.video) {
        player.open(Media(firstMedia.url));
        mediaNow.value = firstMedia.url;
      }
      return () {
        controller.rect.removeListener(listener);
        player.dispose();
      };
    }, []);

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            bottom: 0,
            right: 0,
            child: Swiper(
              loop: false,
              itemBuilder: (context, index) {
                var media = task.medias[index];
                return Align(
                    alignment: Alignment.topCenter,
                    child: media.type == task_model.ContentMainType.video
                        ? SizedBox(
                            width: videoWidth.value,
                            height: videoHeight.value,
                            child: Video(controller: controller),
                          )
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
            ),
          ),
          _positionedTitleAndContent(
              task.title,
              Theme.of(context).textTheme.titleMedium,
              task.content,
              Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  void _resetVideoSize(Rect rect, BuildContext context,
      ValueNotifier<double> videoHeight, ValueNotifier<double> videoWidth) {
    var width = rect.width;
    var height = rect.height;
    if (width > 0 && height > 0) {
      var aspectRatio = width / height;
      var screenRatio = MediaQuery.of(context).size.width /
          MediaQuery.of(context).size.height;
      // center in screen, keep aspect ratio
      if (aspectRatio > screenRatio) {
        width = MediaQuery.of(context).size.width;
        height = width / aspectRatio;
      } else {
        height = MediaQuery.of(context).size.height;
        width = height * aspectRatio;
      }
      videoHeight.value = height;
      videoWidth.value = width;
    }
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

// image mix video view(large content)
class TaskDetailMixedNormalWidget extends HookWidget {
  final task_model.Task task;

  const TaskDetailMixedNormalWidget(this.task, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final player = usePlayer();
    final mediaNow = useState("");
    final controller = useVideoController(player);
    final mediaWidth = useState(MediaQuery.of(context).size.width);
    final mediaHeight = useState(mediaWidth.value);

    useEffect(() {
      _maxRatio(task.medias).then((ratio) {
        mediaHeight.value = ratio * mediaWidth.value;
      });

      var firstMedia = task.medias.first;
      if (firstMedia.type == task_model.ContentMainType.video) {
        player.open(Media(firstMedia.url));
        mediaNow.value = firstMedia.url;
      }
      return () {
        player.dispose();
      };
    }, []);

    return SingleChildScrollView(
      child: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints.expand(height: mediaHeight.value),
            child: Swiper(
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
            ),
          ),
          Padding(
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
          ),
        ],
      ),
    );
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

// image swiper view(large content)
class TaskDetailNormalWidget extends HookWidget {
  final task_model.Task task;

  const TaskDetailNormalWidget(
    this.task, {
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          if (task.images.length == 1)
            GestureDetector(
              onTap: () => previewPhoto(
                  context, task.images.map((e) => e.url).toList(), 0),
              child: Image.file(
                File(task.images.first.url),
                fit: BoxFit.fitWidth,
              ),
            ),
          if (task.images.length > 1)
            ConstrainedBox(
              constraints: const BoxConstraints.expand(height: 300),
              child: Swiper(
                loop: false,
                itemBuilder: (context, index) {
                  final image = task.images[index];
                  return GestureDetector(
                    onTap: () => previewPhoto(
                        context, task.images.map((e) => e.url).toList(), index),
                    child: Image.file(
                      File(image.url),
                      fit: BoxFit.fitWidth,
                    ),
                  );
                },
                indicatorLayout: PageIndicatorLayout.COLOR,
                itemCount: task.images.length,
                pagination: const SwiperPagination(
                    builder: DotSwiperPaginationBuilder(
                        size: 6, activeSize: 6, color: Colors.grey)),
              ),
            ),
          Padding(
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
          ),
        ],
      ),
    );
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

Future<double> _maxRatio(List<task_model.Media> medias) async {
  double ratio = 1;
  await Future.forEach<task_model.Media>(medias, (e) async {
    if (e.type == task_model.ContentMainType.video) {
      var session = await FFprobeKit.getMediaInformation(e.url);
      var videoStream = session.getMediaInformation()?.getStreams().firstWhere((stream) => "video" == stream.getType());
      var videoWidth = videoStream?.getWidth();
      if (videoWidth != null && videoWidth > 0) {
        ratio = max(ratio, videoStream!.getHeight()! / videoWidth);
      }
    } else if (e.type == task_model.ContentMainType.image) {
      var size = ImageSizeGetter.getSize(FileInput(File(e.url)));
      if (size.width > 0) {
        ratio = max(ratio, size.height / size.width);
      }
    }
  });
  return ratio;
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
          logger.e("${videoStream!.getWidth()} * ${videoStream!.getHeight()}");
          ratio = max(ratio, videoStream!.getHeight()! / videoWidth);
          logger.e(videoStream!.getHeight()! / videoWidth);
        }
      } else if (e.type == task_model.ContentMainType.image) {
        var size = ImageSizeGetter.getSize(FileInput(File(e.url)));
        if (size.width > 0) {
          ratio = max(ratio, size.height / size.width);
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

      var firstMedia = task.medias.first;
      if (firstMedia.type == task_model.ContentMainType.video) {
        player.open(Media(firstMedia.url));
        videoNow.value = firstMedia.url;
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