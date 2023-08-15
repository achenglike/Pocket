part of 'tags_cubit.dart';

abstract class TagsState extends Equatable {
  final List<Tag> tags;
  final Exception? error;

  const TagsState({this.tags = const [], this.error});

  @override
  List<Object> get props => [tags];
}

class TagsInit extends TagsState {
  const TagsInit() : super();
}

class TagsValue extends TagsState {
  const TagsValue({super.tags});
}

class TagsFail extends TagsState {
  const TagsFail({super.error});
}