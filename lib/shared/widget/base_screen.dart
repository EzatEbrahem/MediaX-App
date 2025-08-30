import 'package:flutter/material.dart';

import '../../core/utils/route_observer.dart';

class BaseScreen extends StatefulWidget {
  final VoidCallback? onInit;
  final VoidCallback? onDispose;
  final Widget Function(BuildContext context) builder;

  const BaseScreen({
    super.key,
    this.onInit,
    this.onDispose,
    required this.builder,
  });

  @override
  State<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends State<BaseScreen> with RouteAware {
  @override
  void initState() {
    super.initState();
    widget.onInit?.call();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    widget.onDispose?.call();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    widget.onInit?.call();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
