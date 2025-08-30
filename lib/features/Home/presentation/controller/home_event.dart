import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable{}
class NavigationHomeEvent extends HomeEvent{
  final int index;
  NavigationHomeEvent(this.index);
  @override
  List<Object?> get props =>[index];
}