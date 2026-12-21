import 'package:flutter/material.dart';

/// Keeps dialog controllers alive until the route's exit transition completes.
class DialogTextControllerOwner extends StatefulWidget {
  final List<TextEditingController> controllers;
  final Widget child;

  const DialogTextControllerOwner({
    super.key,
    required this.controllers,
    required this.child,
  });

  @override
  State<DialogTextControllerOwner> createState() =>
      _DialogTextControllerOwnerState();
}

class _DialogTextControllerOwnerState extends State<DialogTextControllerOwner> {
  @override
  void dispose() {
    for (final controller in widget.controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
