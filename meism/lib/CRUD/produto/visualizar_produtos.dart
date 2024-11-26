import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:sqflite/sqflite.dart';

class ExibirProdutos extends StatefulWidget {
  final Future<Database> bancoDeDados;
  final int produtoID;
  final String nome;
  final double valorCompra;
  final double valorVenda;
  final double lucro;
  final int quantVenda;
  final int quantCompra;
  final String unidade;
  final DateTime? validade;
  final int estoqueSeguranca;

  const ExibirProdutos({
    super.key,
    required this.bancoDeDados,
    required this.produtoID,
    required this.nome,
    required this.valorCompra,
    required this.valorVenda,
    required this.lucro,
    required this.quantCompra,
    required this.unidade,
    required this.quantVenda,
    required this.validade,
    required this.estoqueSeguranca,
  });

  @override
  _EditarProdutoState createState() => _EditarProdutoState();
}

class _EditarProdutoState extends State<ExibirProdutos> {
  final _globalKey = GlobalKey<FormState>();
  Map<String, dynamic> _informacoes = {};
  late DateTime selectedDate;
  double? _lucro;
  final NumberFormat _formatadorMoeda =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final List<String> _unidades = ['Caixas', 'Quilos', 'Garrafas', 'Unidades'];
  String? _unidadeSelecionada;

  @override
  void initState() {
    super.initState();
    _informacoes = {
      'nome': widget.nome,
      'valorCompra': widget.valorCompra,
      'valorVenda': widget.valorVenda,
      'quantCompra': widget.quantCompra,
      'unidade': widget.unidade,
      'quantVenda': widget.quantVenda,
      'estoqueSeguranca': widget.estoqueSeguranca,
    };
    selectedDate = widget.validade ?? DateTime.now();
    _calcularLucro();
    _unidadeSelecionada = widget.unidade;
  }

  void _calcularLucro() {
    setState(() {
      _lucro = widget.valorVenda - widget.valorCompra;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int avisoEstoque =
        _informacoes['quantCompra'] - _informacoes['quantVenda'];
    Color avisoEstoqueSeguranca =
        avisoEstoque < widget.estoqueSeguranca ? Colors.red : Cores.dourado;

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
      appBar: ModAppBar(
        title: widget.nome,
      ),
      body: SingleChildScrollView(
        child: ModBody(
          children: [
            Padding(
              padding: const EdgeInsets.all(15),
              child: Expanded(
                child: Form(
                  key: _globalKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        initialValue: _informacoes['nome'],
                        decoration: const InputDecoration(
                            filled: true,
                            fillColor: Cores.dourado,
                            labelText: 'Nome do produto',
                            labelStyle: TextStyle(fontSize: 20),
                            enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Cores.laranja))),
                        validator: (value) => value!.trim().isEmpty
                            ? 'O produto precisa de um nome'
                            : null,
                        onSaved: (newValue) => _informacoes['nome'] = newValue,
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        initialValue: _informacoes['valorCompra'].toString(),
                        decoration: const InputDecoration(
                            filled: true,
                            fillColor: Cores.dourado,
                            labelText: 'Valor de Compra',
                            labelStyle: TextStyle(fontSize: 20),
                            enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Cores.laranja))),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final num? parsedValue = num.tryParse(value!);
                          return (parsedValue == null || parsedValue < 0)
                              ? 'Insira um valor válida'
                              : null;
                        },
                        onSaved: (newValue) => _informacoes['valorCompra'] =
                            double.parse(newValue!),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        initialValue: _informacoes['valorVenda'].toString(),
                        decoration: const InputDecoration(
                            filled: true,
                            fillColor: Cores.dourado,
                            labelText: 'Valor de Venda',
                            labelStyle: TextStyle(fontSize: 20),
                            enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Cores.laranja))),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final num? parsedValue = num.tryParse(value!);
                          return (parsedValue == null || parsedValue < 0)
                              ? 'Insira um valor válida'
                              : null;
                        },
                        onSaved: (newValue) => _informacoes['valorVenda'] =
                            double.parse(newValue!),
                      ),
                      const SizedBox(height: 15),
                      if (_lucro != null)
                        Text(
                          "Lucro bruto: ${_formatadorMoeda.format(_lucro)}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              initialValue:
                                  _informacoes['quantCompra'].toString(),
                              decoration: const InputDecoration(
                                  filled: true,
                                  fillColor: Cores.dourado,
                                  labelText: 'Quantidade de Compra',
                                  labelStyle: TextStyle(fontSize: 20),
                                  enabledBorder: UnderlineInputBorder(
                                      borderSide:
                                          BorderSide(color: Cores.laranja))),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                final quantidadeCompra = int.tryParse(value!);
                                if (quantidadeCompra == null ||
                                    quantidadeCompra < 0) {
                                  return 'Insira uma quantidade válida';
                                }
                                return null;
                              },
                              onSaved: (newValue) =>
                                  _informacoes['quantCompra'] =
                                      int.parse(newValue!),
                            ),
                          ),
                          Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<String>(
                                value: _unidadeSelecionada ??
                                    _informacoes['unidade'],
                                items: _unidades.map((String unidade) {
                                  return DropdownMenuItem<String>(
                                    value: unidade,
                                    child: Text(unidade),
                                  );
                                }).toList(),
                                onChanged: (String? novaUnidade) {
                                  setState(() {
                                    _unidadeSelecionada = novaUnidade;
                                  });
                                },
                                onSaved: (String? novaUnidade) {
                                  _informacoes['unidade'] = novaUnidade;
                                },
                                decoration: const InputDecoration(
                                  filled: true,
                                  fillColor: Cores.amarelo,
                                  labelText: "Unidade",
                                  labelStyle: TextStyle(fontSize: 20),
                                  enabledBorder: UnderlineInputBorder(
                                      borderSide:
                                          BorderSide(color: Cores.laranja)),
                                ),
                              ))
                        ],
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        initialValue: _informacoes['quantVenda'].toString(),
                        decoration: InputDecoration(
                            filled: true,
                            fillColor: avisoEstoqueSeguranca,
                            labelText: 'Quantidade de Venda',
                            labelStyle: const TextStyle(fontSize: 20),
                            enabledBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: Cores.laranja))),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final quantidadeVenda = int.tryParse(value!);
                          final quantidadeCompra = _informacoes['quantCompra'];
                          if (quantidadeVenda == null || quantidadeVenda < 0) {
                            return 'Insira uma quantidade válida';
                          } else if (quantidadeVenda > quantidadeCompra) {
                            return 'A quantidade de venda precisa ser menor';
                          }
                          return null;
                        },
                        onSaved: (newValue) =>
                            _informacoes['quantVenda'] = int.parse(newValue!),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        initialValue:
                            _informacoes['estoqueSeguranca'].toString(),
                        decoration: const InputDecoration(
                            filled: true,
                            fillColor: Cores.dourado,
                            labelText: 'Estoque de Segurança',
                            labelStyle: TextStyle(fontSize: 20),
                            enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: Cores.laranja))),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final estoqueSeguranca = int.tryParse(value!);
                          final quantidadeCompra = _informacoes['quantCompra'];
                          if (estoqueSeguranca == null ||
                              estoqueSeguranca < 0) {
                            return 'Insira um estoque de segurança válido';
                          } else if (estoqueSeguranca > quantidadeCompra) {
                            return 'O estoque de segurança precisa ser menor';
                          }
                          return null;
                        },
                        onSaved: (newValue) =>
                            _informacoes['estoqueSeguranca'] =
                                int.parse(newValue!),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Cores.dourado),
                            onPressed: () => _selecionarData(context),
                            child: const Text(
                              'Selecionar validade',
                              style:
                                  TextStyle(color: Colors.black, fontSize: 17),
                            ),
                          ),
                          Text(
                            DateFormat('dd/MM/yyyy').format(selectedDate),
                            style: const TextStyle(fontSize: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Cores.dourado),
                        onPressed: () => _salvarProdutoEditado(context),
                        icon: const Icon(
                          Icons.save,
                          color: Colors.black,
                        ),
                        label: const Text(
                          'Salvar alterações',
                          style: TextStyle(color: Colors.black, fontSize: 17),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Cores.dourado,
        onPressed: () => _confirmarExclusao(context),
        child: const Icon(Icons.delete),
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime(2120));

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  _salvarProdutoEditado(BuildContext context) async {
    if (!_globalKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Há erro em algum dos campos!')));
      return;
    }

    _globalKey.currentState!.save();

    var atualizarBD = {
      'nome': _informacoes['nome'],
      'valorCompra': _informacoes['valorCompra'],
      'valorVenda': _informacoes['valorVenda'],
      'quantCompra': _informacoes['quantCompra'],
      'quantVenda': _informacoes['quantVenda'],
      'validade': selectedDate.toIso8601String(),
      'unidade': _unidadeSelecionada,
    };

    final bd = await widget.bancoDeDados;
    await bd.update('produtos', atualizarBD,
        where: 'id = ?', whereArgs: [widget.produtoID]);

    Navigator.of(context).pop(true);
  }

  void _confirmarExclusao(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Confirmar exclusão'),
            content:
                const Text('Você tem certeza que deseja excluir o produto?'),
            actions: <Widget>[
              TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancelar')),
              TextButton(
                onPressed: () async {
                  await _excluirProduto(context);
                  Navigator.of(context).pop(true);
                },
                child: const Text('Excluir'),
              )
            ],
          );
        });
  }

  Future<void> _excluirProduto(BuildContext context) async {
    final bd = await widget.bancoDeDados;
    await bd.delete('produtos', where: 'id = ?', whereArgs: [widget.produtoID]);
    Navigator.of(context).pop(true);
  }
}
