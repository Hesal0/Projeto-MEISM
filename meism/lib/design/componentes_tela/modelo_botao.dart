import 'package:flutter/material.dart';
import 'package:meism/design/cores.dart';

class Botao extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final double? fontSize;

  const Botao(
      {super.key, required this.onPressed, required this.label, this.fontSize});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Cores.dourado,
        ),
        onPressed: onPressed,
        child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: fontSize ?? 38, color: Colors.black)),
      ),
    );
  }
}
