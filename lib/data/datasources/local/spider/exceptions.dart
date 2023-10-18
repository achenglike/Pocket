class SpiderException implements Exception {
  final String message;

  SpiderException(this.message);

  @override
  String toString() => "message:$message";
}
