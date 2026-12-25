// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

class LocalTaskNoFoundException implements Exception {
  final String taskId;
  final String message;

  LocalTaskNoFoundException(this.taskId,
      {this.message = "task not found locally"});

  @override
  String toString() => "taskId:$taskId message:$message";
}
