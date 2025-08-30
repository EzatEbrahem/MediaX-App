import 'package:flutter_bloc/flutter_bloc.dart';

import 'connection_event.dart';
import 'connection_state.dart';

class ConnectionBlocs extends Bloc<ConnectionEvent, ConnectionStates> {
  ConnectionBlocs() : super(ConnectionStates()) {
    on<ConnectionChanged>((event, emit) {
      emit(state.copyWith(isConnected: event.isConnected));
    });
  }
}