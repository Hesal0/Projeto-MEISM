import 'package:flutter/material.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:sqflite/sqflite.dart';

class CriarEstoques extends StatefulWidget {
  final Future<Database> bancoDeDados;
  const CriarEstoques({super.key, required this.bancoDeDados});

  @override
  State<CriarEstoques> createState() => _CriarEstoqueState();
}

class _CriarEstoqueState extends State<CriarEstoques> {
  final TextEditingController _controladorNome = TextEditingController();

  Future<void> criarEstoque(String nome) async {
    final Database bd = await widget.bancoDeDados;
    await bd.insert('estoques', {'nome': nome},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(
        title: 'Criar Estoque',
      ),
      body: ModBody(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                TextField(
                  controller: _controladorNome,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Cores.dourado,
                    labelText: "Nome do Estoque",
                    labelStyle: TextStyle(fontSize: 20),
                    enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Cores.laranja)),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Cores.dourado),
                  onPressed: () async {
                    await criarEstoque(_controladorNome.text);
                    _controladorNome.clear();
                  },
                  child: const Text(
                    "Criar Estoque",
                    style: TextStyle(color: Colors.black, fontSize: 17),
                  ),
                )
              ],
            ),
          )
        ],
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
