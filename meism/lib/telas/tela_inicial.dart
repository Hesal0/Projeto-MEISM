import 'package:flutter/material.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botao.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/CRUD/estoque/lista_estoques.dart';
import 'package:meism/graficos/lista_graficos_estoques.dart';
import 'package:sqflite/sqflite.dart';

class TelaInicial extends StatelessWidget {
  final Future<Database> bancoDeDados;
  const TelaInicial({super.key, required this.bancoDeDados});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(
        title: 'Início',
      ),
      body: ModBody(
        children: [
          Botao(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            ListaEstoques(bancoDeDados: bancoDeDados)));
              },
              label: "Estoques"),
          const SizedBox(
            height: 20,
          ),
          Botao(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ListaGraficosEstoques(
                              bancoDeDados: bancoDeDados,
                              nome: '',
                            )));
              },
              label: "Gráficos"),
          const SizedBox(height: 20),
        ],
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
