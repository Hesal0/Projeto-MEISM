import 'package:flutter/material.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:meism/CRUD/produto/criar_produtos.dart';
import 'package:meism/CRUD/produto/visualizar_produtos.dart';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';

class ListaProdutos extends StatefulWidget {
  final Future<Database> bancoDeDados;
  final int estoqueId;
  final String nome;

  const ListaProdutos({
    super.key,
    required this.bancoDeDados,
    required this.estoqueId,
    required this.nome,
  });

  @override
  State<ListaProdutos> createState() => _TelaExibirProdutosState();
}

class _TelaExibirProdutosState extends State<ListaProdutos> {
  List<Map<String, dynamic>> _produtos = [];

  @override
  void initState() {
    super.initState();
    renovarProdutos();
  }

  Future<void> atualizarProdutos(
      int id,
      String nome,
      double valorCompra,
      double valorVenda,
      double lucro,
      int quantCompra,
      int quantVenda,
      DateTime validade,
      int estoqueSeguranca) async {
    final Database bd = await widget.bancoDeDados;
    await bd.update(
        'produtos',
        {
          'nome': nome,
          'valorCompra': valorCompra,
          'valorVenda': valorVenda,
          'lucro': lucro,
          'quantCompra': quantCompra,
          'quantVenda': quantVenda,
          'validade': validade.toIso8601String(),
          'estoqueSeguranca': estoqueSeguranca,
        },
        where: 'id = ?',
        whereArgs: [id]);
  }

  Future<void> deletarProdutos(int id) async {
    final Database bd = await widget.bancoDeDados;
    await bd.delete('produtos', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> renovarProdutos() async {
    final Database bd = await widget.bancoDeDados;
    final List<Map<String, dynamic>> mapa = await bd.query(
      'produtos',
      where: 'estoqueId = ?',
      whereArgs: [widget.estoqueId],
    );
    setState(() {
      _produtos = mapa.map((produto) {
        print('Valor da validade: ${produto['validade']}');
        return {
          ...produto,
          'valorCompra': (produto['valorCompra'] as num).toDouble(),
          'valorVenda': (produto['valorVenda'] as num).toDouble(),
          'lucro': (produto['lucro'] as num).toDouble(),
          'validade': DateTime.parse(produto['validade']),
        };
      }).toList();

      _produtos.sort((a, b) {
        DateTime validadeA = a['validade'] as DateTime;
        DateTime validadeB = b['validade'] as DateTime;
        return validadeA.compareTo(validadeB);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      appBar: ModAppBar(
        title: widget.nome,
      ),
      body: ModBody(children: [
        Expanded(
          child: ListView.builder(
            itemCount: _produtos.length,
            itemBuilder: (context, index) {
              final produto = _produtos[index];
              final quantidade = produto['quantCompra'] - produto['quantVenda'];
              final validadeBR =
                  DateFormat('dd/MM/yyyy').format(produto['validade']);
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  tileColor: Cores.dourado,
                  title: Text(
                    produto['nome'],
                    style: const TextStyle(fontSize: 20),
                  ),
                  subtitle: Text(
                    'Quantidade: $quantidade - Validade: $validadeBR',
                    style: const TextStyle(fontSize: 16),
                  ),
                  onTap: () async {
                    final resultado = await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ExibirProdutos(
                                  bancoDeDados: widget.bancoDeDados,
                                  produtoID: produto['id'],
                                  nome: produto['nome'],
                                  valorCompra: produto['valorCompra'],
                                  valorVenda: produto['valorVenda'],
                                  lucro: produto['lucro'],
                                  quantCompra: produto['quantCompra'],
                                  unidade: produto['unidade'],
                                  quantVenda: produto['quantVenda'],
                                  validade: produto['validade'],
                                  estoqueSeguranca: produto['estoqueSeguranca'],
                                )));
                    if (resultado == true) {
                      renovarProdutos();
                    }
                  },
                ),
              );
            },
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Cores.dourado,
        onPressed: () async {
          await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => CriarProdutos(
                      bancoDeDados: widget.bancoDeDados,
                      estoqueId: widget.estoqueId)));
          renovarProdutos();
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
