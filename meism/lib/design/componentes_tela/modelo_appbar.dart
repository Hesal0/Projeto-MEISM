import 'package:flutter/material.dart';
import 'package:meism/design/cores.dart';

class ModAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const ModAppBar({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
        backgroundColor: Cores.dourado,
        title: Text(
          title,
          style: const TextStyle(fontSize: 25, color: Colors.black),
        ),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(15),
          bottomRight: Radius.circular(15),
        )));
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
