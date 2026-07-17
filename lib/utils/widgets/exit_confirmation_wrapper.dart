import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'exit_confirmation_dialog.dart';

class ExitConfirmationWrapper extends StatelessWidget {
  final Widget child;
  final bool canPop;

  const ExitConfirmationWrapper({
    super.key,
    required this.child,
    this.canPop = false,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => const ExitConfirmationDialog(),
        );
        if (shouldExit == true) {
          SystemNavigator.pop();
        }
      },
      child: child,
    );
  }
}
