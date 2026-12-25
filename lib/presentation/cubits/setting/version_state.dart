// Copyright (c) 2023, Cage. https://github.com/achenglike
// for details. All rights reserved. Use of this source code is governed by a
// AGPL-3.0 license that can be found in the LICENSE file.

part of 'version_cubit.dart';

class VersionState extends Equatable {
  final String version;
  final String buildNumber;
  final Version? newVersion;

  const VersionState(this.version, this.buildNumber, {this.newVersion});

  @override
  List<Object> get props => [version, buildNumber, newVersion ?? ""];
}