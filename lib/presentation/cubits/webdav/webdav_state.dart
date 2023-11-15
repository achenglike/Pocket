part of 'webdav_cubit.dart';

abstract class WebDAVState extends Equatable {
  final List medias;
  final Exception? error;

  const WebDAVState({this.medias = const [], this.error});

  @override
  List<Object> get props => [medias];

}

class WebDAVInit extends WebDAVState {
  const WebDAVInit() : super();
}

class WebDAVValue extends WebDAVState {
  const WebDAVValue({super.medias});
}

class WebDAVFail extends WebDAVState {
  const WebDAVFail({super.error});
}

