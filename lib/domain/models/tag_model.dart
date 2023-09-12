import 'package:equatable/equatable.dart';

class Tag with EquatableMixin{
  int id;
  String name;

  Tag(this.id, this.name);

  @override
  List<Object?> get props => [id, name];
}
