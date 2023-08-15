import 'dart:convert';

class SpiderScript {
  String id;
  String name;
  String description;
  String triggerRegex;
  String parseAsset;
  String entryMethod;
  String updateTime;
  int versionCode;
  int weight;
  String? localPath;

  SpiderScript({
    required this.id,
    required this.name,
    required this.description,
    required this.triggerRegex,
    required this.parseAsset,
    required this.entryMethod,
    required this.updateTime,
    required this.versionCode,
    this.weight = 0,
  });

  static SpiderScript fromJson(String content) {
    var map = jsonDecode(content);
    return SpiderScript(
      id: map["id"],
      name: map["name"],
      description: map["description"],
      triggerRegex: map["triggerRegex"],
      parseAsset: map["parseAsset"],
      entryMethod: map["entryMethod"],
      updateTime: map["updateTime"],
      versionCode: map["versionCode"],
    );
  }

  String toJson() {
    return jsonEncode({
      "id": id,
      "name": name,
      "description": description,
      "triggerRegex": triggerRegex,
      "parseAsset": parseAsset,
      "entryMethod": entryMethod,
      "updateTime": updateTime,
      "versionCode": versionCode,
    });
  }
}
