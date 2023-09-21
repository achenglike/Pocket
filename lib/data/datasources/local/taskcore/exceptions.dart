class LocalTaskNoFoundException implements Exception {
  final String taskId;
  final String message;

  LocalTaskNoFoundException(this.taskId,
      {this.message = "task not found locally"});

  @override
  String toString() => "taskId:$taskId message:$message";
}
