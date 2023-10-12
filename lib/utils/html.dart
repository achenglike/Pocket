import 'package:html/parser.dart';
import 'package:pocket/utils/logger.dart';

import 'string.dart';

String imgSrcFix(String html) {
  var document = parse(html);
  document.querySelectorAll("img").forEach((element) {
    var srcValue = element.attributes["src"];
    if (srcValue != null && srcValue.startsWith("//")) {
      element.attributes["src"] = "http:$srcValue";
    }
  });
  return document.outerHtml;
}

// parse html string and extract image url to list
List<String> extractImageUrl(String html) {
  List<String> urls = [];
  var document = parse(html);
  document.querySelectorAll("img").forEach((element) {
    var srcValue = element.attributes["src"];
    if (srcValue != null && !srcValue.startsWith("data:image")) {
      urls.add(srcValue);
    }
  });
  return urls;
}

// parse html string and extract video url to list
List<String> extractVideoUrl(String html) {
  List<String> urls = [];
  var document = parse(html);
  document.querySelectorAll("video").forEach((element) {
    urls.add(element.attributes["src"] ?? "");
  });
  return urls;
}

enum UrlMediaType {
  image, video, other
}
/// [type] used for default file ext name
String? getFileNameFromUrl(String url, { UrlMediaType type = UrlMediaType.other }) {
  try {
    Uri uri = Uri.parse(url);
    List<String> pathSegments = uri.pathSegments;
    if (pathSegments.isNotEmpty) {
      String fileName = pathSegments.last;
      if (!fileName.contains(".")) {
        String defaultExt = "";
        if (type == UrlMediaType.video) {
          defaultExt = ".mp4";
        } else if (type == UrlMediaType.image) {
          defaultExt = ".jpg";
        }
        fileName = "${calculateMD5(url.replaceFirst(uri.host, ""))}$defaultExt";
      }
      return fileName;
    }
  } catch (e, stacktrace) {
    logger.e(stacktrace);
  }
  return null;
}
//
//
// String? getFileNameFromUrl(String url) {
//   try {
//     Uri uri = Uri.parse(url);
//     List<String> pathSegments = uri.pathSegments;
//     if (pathSegments.isNotEmpty) {
//       String fileName = pathSegments.last;
//       if (!fileName.contains(".")) {
//         // case douyin https://www.iesdouyin.com/aweme/v1/playwm/?video_id=v0300fg10000cibben3c77u4sniraf3g&ratio=720p&line=0
//         if (uri.queryParameters.containsKey("video_id")) {
//           return "${uri.queryParameters["video_id"]}.mp4";
//         }
//         fileName = "${calculateMD5(url.replaceFirst(uri.host, ""))}.jpg";
//       }
//       return fileName;
//     }
//   } catch (e, stacktrace) {
//     logger.e(stacktrace);
//   }
//   return null;
// }
//
