import 'package:flutter/material.dart';
import 'package:meism/design/cores.dart';

class ModBotAppBar extends StatelessWidget {
  const ModBotAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const BottomAppBar(
      color: Cores.dourado,
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(
            'MEISM',
            style: TextStyle(
              fontSize: 20,
              color: Colors.black,
            ),
          )
        ]),
      ),
    );
  }
}
