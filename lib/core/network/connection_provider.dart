import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'check_network.dart';
import 'controller/connection_bloc.dart';
import 'controller/connection_event.dart';

class ConnectionProvider extends StatelessWidget {
  final Widget child;
  const ConnectionProvider({super.key,required this.child});

  @override
  Widget build(BuildContext context) {
    final service = InternetConnectionService();
    final bloc = ConnectionBlocs();

    service.connectionStream.listen((isConnected) {
      bloc.add(ConnectionChanged(isConnected));
    });

    return BlocProvider(
      create: (_) => bloc,
      child: child,
    );
  }
}
