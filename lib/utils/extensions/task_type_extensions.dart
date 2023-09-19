import 'package:intl/intl.dart';
import 'package:pocket/domain/models/task_model.dart';

extension TaskTypeExtensions on Task {
  TaskViewType get viewType => _analyseType();

  TaskViewType _analyseType() {
    if (richText) return TaskViewType.richText;
    var videos = medias.where((e) => e.type == ContentMainType.video);
    var images = medias.where((e) => e.type == ContentMainType.image);
    if (videos.isNotEmpty) {
      return images.isNotEmpty ? (Bidi.stripHtmlIfNeeded(content).trim().length < 800 ? TaskViewType.mixedNormal: TaskViewType.mixedFull) : TaskViewType.video;
    }
    if (images.isNotEmpty && Bidi.stripHtmlIfNeeded(content).trim().length < 800) return TaskViewType.fullImage;
    return TaskViewType.normal;
  }
}

enum TaskViewType { normal, fullImage, video, richText, mixedFull, mixedNormal }
