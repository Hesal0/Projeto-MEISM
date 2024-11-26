import 'package:flutter/material.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:meism/CRUD/estoque/manejar_estoques.dart';
import 'package:meism/CRUD/produto/lista_produtos.dart';
import 'package:sqflite/sqflite.dart';

class ListaEstoques extends StatefulWidget {
  final Future<Database> bancoDeDados;
  const ListaEstoques({super.key, required this.bancoDeDados});

  @override
  State<ListaEstoques> createState() => _TelaEstoqueState();
}

class _TelaEstoqueState extends State<ListaEstoques> {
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
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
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
                            builder: (context) => ListaProdutos(
                                  bancoDeDados: widget.bancoDeDados,
                                  estoqueId: estoque['id'],
                                  nome: estoque['nome'],
                                )));
                  },
                ),
              );
            },
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Cores.dourado,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  CrudEstoques(bancoDeDados: widget.bancoDeDados),
            ),
          ).then((_) => atualizarListaEstoque());
        },
        child: const Icon(Icons.settings),
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
