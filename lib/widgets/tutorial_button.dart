import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

class TutorialButton extends StatelessWidget {
  final BuildContext context;
  final List<GlobalKey> showcaseKeys;

  const TutorialButton({
    super.key,
    required this.context,
    required this.showcaseKeys,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.help_outline, color: Colors.white, size: 30),
      onPressed: () {
        ShowCaseWidget.of(this.context).startShowCase(showcaseKeys);
      },
    );
  }
}
