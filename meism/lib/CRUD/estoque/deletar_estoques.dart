import 'package:flutter/material.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:sqflite/sqflite.dart';

class DeletarEstoques extends StatefulWidget {
  final Future<Database> bancoDeDados;
  const DeletarEstoques({super.key, required this.bancoDeDados});

  @override
  State<DeletarEstoques> createState() => _DeletarEstoquesState();
}

class _DeletarEstoquesState extends State<DeletarEstoques> {
  List<Map<String, dynamic>> _estoques = [];

  @override
  void initState() {
    super.initState();
    _carregarEstoques();
  }

  Future<void> _carregarEstoques() async {
    final Database bd = await widget.bancoDeDados;
    final List<Map<String, dynamic>> estoques = await bd.query('estoques');
    setState(() {
      _estoques = estoques;
    });
  }

  Future<void> _deletarEstoques(int id) async {
    final Database bd = await widget.bancoDeDados;

    await bd.delete(
      'produtos',
      where: 'estoqueId = ?',
      whereArgs: [id],
    );
    await bd.delete(
      'estoques',
      where: 'id = ?',
      whereArgs: [id],
    );
    _carregarEstoques();
  }

  void _confirmacao1(BuildContext context, int id) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirmar exclusão'),
            content: const Text('Tem certeza de que deseja apagar o estoque?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _confirmacao2(context, id);
                },
                child: const Text('Apagar'),
              )
            ],
          );
        });
  }

  void _confirmacao2(BuildContext context, int id) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Deseja mesmo apagar o estoque?'),
            content: const Text('Não haverá como recuperar o que for apagado!'),
            actions: [
              TextButton(
                onPressed: () async {
                  await _deletarEstoques(id);
                  Navigator.of(context).pop();
                },
                child: const Text('Apagar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Cancelar'),
              )
            ],
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(
        title: 'Deletar Estoque',
      ),
      body: ModBody(
        children: [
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
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          _confirmacao1(context, estoque['id']);
                        },
                      ),
                    ),
                  );
                }),
          )
        ],
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
