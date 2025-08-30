import 'package:equatable/equatable.dart';

abstract class GetStartedEvent extends Equatable{}
class GetStartedNextEvent extends GetStartedEvent{
  final int index;
   GetStartedNextEvent(this.index);
  @override
  List<Object?> get props =>[index];
}