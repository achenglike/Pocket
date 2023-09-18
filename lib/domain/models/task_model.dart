import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

const int taskStateWaiting = 0;
const int taskStateLoading = 1;
const int taskStateFinish = 2;
const int taskStateFail = -1;

class ContentMainType {
  final String value;

  const ContentMainType._(this.value);

  static const ContentMainType text = ContentMainType._("text");
  static const ContentMainType image = ContentMainType._("image");
  static const ContentMainType application = ContentMainType._("application");
  static const ContentMainType video = ContentMainType._("video");
  static const ContentMainType audio = ContentMainType._("audio");

  @override
  String toString() => value;
}

class Media with EquatableMixin{
  String url;
  String contentMainType;
  Map<String, String> headers;

  Media(this.url, this.contentMainType, {this.headers = const {}});

  Media.fromJson(Map<String, dynamic> json)
      : url = json['url'], contentMainType = json['contentMainType'] ?? ContentMainType.image.value,
        headers = json['headers'] is Map ? Map<String, String>.from(json['headers']) : const {};

  Map<String, dynamic> toJson() => {
        'url': url,
        'contentMainType': contentMainType,
        'headers': headers,
      };

  @override
  List<Object?> get props => [url, headers];
}

extension TaskTmp on Task {
  List<Media> get images => medias
      .where(
          (element) => element.contentMainType == ContentMainType.image.value)
      .toList();

  List<Media> get videos => medias
      .where(
          (element) => element.contentMainType == ContentMainType.video.value)
      .toList();

  List<Media> get files => medias
      .where((element) =>
          element.contentMainType != ContentMainType.video.value &&
          element.contentMainType != ContentMainType.image.value)
      .toList();
}

class Task with EquatableMixin {
  String id;
  String url;
  String redirectUrl;
  String title;
  String content;
  bool richText;
  Media? cover;
  List<Media> medias;
  int createTime;
  int state;

  Task._make(
      this.id,
      this.url,
      this.redirectUrl,
      this.title,
      this.content,
      this.richText,
      this.cover,
      this.medias,
      this.createTime,
      this.state);

  Task.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        url = json['url'],
        redirectUrl = json['redirectUrl']?? "",
        title = json['title'] ?? "",
        content = json['content'] ?? "",
        richText = json['richText'] ?? false,
        cover = json['cover'] is Map ? Media.fromJson(json['cover']) : null,
        medias = List<Media>.from(
            (json['medias'] as List? ?? []).map((e) => Media.fromJson(e))),
        createTime = json['createTime'],
        state = json['state'];

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'redirectUrl': redirectUrl,
        'title': title,
        'content': content,
        'richText': richText,
        'cover': cover?.toJson(),
        'medias': medias.map((e) => e.toJson()).toList(),
        'createTime': createTime,
        'state': state,
      };

  @override
  List<Object?> get props => [
        id,
        url,
        redirectUrl,
        title,
        content,
        richText,
        cover,
        medias,
        createTime,
        state
      ];
}

Task newTask(String url, String redirectUrl, String title, String content,
    {bool richText = false,
    Media? cover,
    List<Media> medias = const [],
    int state = taskStateWaiting}) {
  return Task._make(
      const Uuid().v4(),
      url,
      redirectUrl,
      title,
      content,
      richText,
      cover,
      medias,
      DateTime.now().millisecondsSinceEpoch,
      state);
}

class DownNow {
  Task task;
  int percentage;

  DownNow(this.task, this.percentage);
}

class TaskSize {
  int success;
  int pending;
  int fail;

  TaskSize(this.success, this.pending, this.fail);
}
