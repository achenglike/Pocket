part of 'log_cubit.dart';

abstract class LogState extends Equatable {
  final List<String> lines;

  const LogState(this.lines);

  @override
  List<Object> get props => [lines];
}

class LogInitial extends LogState {
  LogInitial() : super([]);
}

class LogValue extends LogState {
  const LogValue(super.lines);
}
