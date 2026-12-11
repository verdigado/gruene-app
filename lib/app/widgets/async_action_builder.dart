import 'package:flutter/material.dart';

/// Runs [action] at most once at a time.
class AsyncActionBuilder extends StatefulWidget {
  final Future<void> Function() action;
  final Widget Function(BuildContext context, VoidCallback? onPressed) builder;

  const AsyncActionBuilder({super.key, required this.action, required this.builder});

  @override
  State<AsyncActionBuilder> createState() => _AsyncActionBuilderState();
}

class _AsyncActionBuilderState extends State<AsyncActionBuilder> {
  bool _running = false;

  Future<void> _run() async {
    if (_running) return;
    setState(() => _running = true);
    try {
      await widget.action();
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _running ? null : _run);
}
