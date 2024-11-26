import 'package:flutter/material.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:sqflite/sqflite.dart';

class RenomearEstoques extends StatefulWidget {
  final Future<Database> bancoDeDados;
  const RenomearEstoques({super.key, required this.bancoDeDados});

  @override
  State<RenomearEstoques> createState() => _RenomearEstoqueState();
}

class _RenomearEstoqueState extends State<RenomearEstoques> {
  List<Map<String, dynamic>> _estoques = [];
  final TextEditingController _controladorNome = TextEditingController();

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

  Future<void> _renomearEstoque(int id, String novoNome) async {
    final Database bd = await widget.bancoDeDados;
    await bd.update(
      'estoques',
      {'nome': novoNome},
      where: 'id = ?',
      whereArgs: [id],
    );
    _carregarEstoques();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(
        title: 'Renomear Estoque',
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
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      _controladorNome.text = estoque['nome'];
                      showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Renomear Estoque'),
                              content: TextField(
                                controller: _controladorNome,
                                decoration: const InputDecoration(
                                  filled: true,
                                  hintText: 'Renomeie o estoque',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () async {
                                    await _renomearEstoque(
                                        estoque['id'], _controladorNome.text);
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text('Salvar'),
                                )
                              ],
                            );
                          });
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ]),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
