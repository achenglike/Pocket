part of 'url_parsing_cubit.dart';

@immutable
abstract class UrlParsingState extends Equatable {
  final String? url;

  const UrlParsingState({this.url});

  @override
  List<Object?> get props => [];
}

class UrlParsingNow extends UrlParsingState {
  const UrlParsingNow(String url) : super(url: url);
}

class UrlParsingNone extends UrlParsingState {
  const UrlParsingNone() : super(url: null);
}
