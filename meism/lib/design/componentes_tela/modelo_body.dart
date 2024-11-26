import 'package:flutter/material.dart';

class ModBody extends StatelessWidget {
  final List<Widget> children;

  const ModBody({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: children,
        ));
  }
}
