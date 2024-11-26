import 'package:flutter/material.dart';
import 'package:meism/telas/tela_inicial.dart';
import 'package:sqflite/sqflite.dart';
import 'bd/banco_de_dados.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final Future<Database> bancoDeDados = BDProvedor.instance.bancoDeDados;

  runApp(MyApp(
    bancoDeDados: bancoDeDados,
  ));
}

class MyApp extends StatelessWidget {
  final Future<Database> bancoDeDados;
  const MyApp({super.key, required this.bancoDeDados});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TelaInicial(bancoDeDados: bancoDeDados),
    );
  }
}
