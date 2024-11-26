import 'package:flutter/material.dart';
import 'package:meism/graficos/grafico_quantidade_estoque.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:sqflite/sqflite.dart';

class ListaGraficosEstoques extends StatefulWidget {
  final Future<Database> bancoDeDados;
  final String nome;
  const ListaGraficosEstoques(
      {super.key, required this.bancoDeDados, required this.nome});

  @override
  State<ListaGraficosEstoques> createState() => _TelaGradicosEstoqueState();
}

class _TelaGradicosEstoqueState extends State<ListaGraficosEstoques> {
  List<Map<String, dynamic>> _estoques = [];

  @override
  void initState() {
    super.initState();
    atualizarListaEstoque();
  }

  Future<void> atualizarListaEstoque() async {
    final Database bd = await widget.bancoDeDados;
    final List<Map<String, dynamic>> mapas = await bd.query('estoques');
    setState(() {
      _estoques = mapas;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(
        title: 'Estoques',
      ),
      body: ModBody(children: [
        Expanded(
          child: ListView.builder(
            itemCount: _estoques.length,
            itemBuilder: (context, index) {
              final estoque = _estoques[index];
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  tileColor: Cores.dourado,
                  title: Text(
                    estoque['nome'],
                    style: const TextStyle(fontSize: 20),
                  ),
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => GraficoQuantidadeEstoque(
                                estoqueId: estoque['id'])));
                  },
                ),
              );
            },
          ),
        )
      ]),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
