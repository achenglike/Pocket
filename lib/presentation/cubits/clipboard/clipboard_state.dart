part of 'clipboard_cubit.dart';

abstract class ClipboardState extends Equatable {
  const ClipboardState();
}

class ClipboardInitial extends ClipboardState {
  @override
  List<Object> get props => [];
}

class ClipboardValue extends ClipboardState {
  final String info;
  final String url;

  const ClipboardValue(this.info, this.url);

  @override
  List<Object> get props => [info, url];
}
