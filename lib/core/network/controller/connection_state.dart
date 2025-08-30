import 'package:equatable/equatable.dart';

class ConnectionStates extends Equatable {
  final bool isConnected;
  const ConnectionStates({
    this.isConnected=true
  });

  ConnectionStates copyWith({
    bool? isConnected
  }) {
    return ConnectionStates(
      isConnected: isConnected??this.isConnected
    );
  }


  @override
  List<Object?> get props => [isConnected];
}