import 'package:flutter/material.dart';
import 'package:meism/CRUD/estoque/deletar_estoques.dart';
import 'package:meism/CRUD/estoque/renomear_estoques.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botao.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/CRUD/estoque/criar_estoques.dart';
import 'package:sqflite/sqflite.dart';

class CrudEstoques extends StatelessWidget {
  final Future<Database> bancoDeDados;
  const CrudEstoques({super.key, required this.bancoDeDados});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(
        title: 'Manejar Estoques',
      ),
      body: ModBody(
        children: [
          Botao(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            CriarEstoques(bancoDeDados: bancoDeDados)));
              },
              label: "Criar Estoque"),
          const SizedBox(
            height: 20,
          ),
          Botao(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          RenomearEstoques(bancoDeDados: bancoDeDados)));
            },
            label: "Renomear Estoque",
            fontSize: 35,
          ),
          const SizedBox(
            height: 20,
          ),
          Botao(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            DeletarEstoques(bancoDeDados: bancoDeDados)));
              },
              label: "Apagar Estoque"),
          const SizedBox(
            height: 20,
          ),
        ],
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
