import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:meism/design/cores.dart';
import 'package:sqflite/sqflite.dart';

class CriarProdutos extends StatefulWidget {
  final Future<Database> bancoDeDados;
  final int estoqueId;

  const CriarProdutos(
      {super.key, required this.bancoDeDados, required this.estoqueId});

  @override
  State<CriarProdutos> createState() => _InserirProdutoState();
}

class _InserirProdutoState extends State<CriarProdutos> {
  final TextEditingController _controladorNome = TextEditingController();
  final TextEditingController _controladorValorCompra = TextEditingController();
  final TextEditingController _controladorValorVenda = TextEditingController();
  final TextEditingController _controladorQuantidadeCompra =
      TextEditingController();
  final TextEditingController _controladorQuantidadeVenda =
      TextEditingController();
  final TextEditingController _controladorEstoqueSeguranca =
      TextEditingController();

  final _chaveForm = GlobalKey<FormState>();
  double? _lucro;
  DateTime _escolherValidade = DateTime.now();
  String? _unidadeProduto;

  void _selecionarValidade() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2120),
    ).then((value) {
      if (value != null) {
        setState(() {
          _escolherValidade = value;
        });
      }
    });
  }

  final NumberFormat _formatadorMoeda =
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  Future<void> inserirProduto(
      String nome,
      String valorCompra,
      String valorVenda,
      double lucro,
      String quantCompra,
      String unidade,
      String quantVenda,
      DateTime validade,
      String estoqueSeguranca) async {
    final Database bd = await widget.bancoDeDados;
    String valorAjustadoCompra = valorCompra.replaceAll(',', '.');
    String valorAjustadoVenda = valorVenda.replaceAll(',', '.');
    await bd.insert(
      'produtos',
      {
        'nome': nome,
        'valorCompra': double.parse(valorAjustadoCompra),
        'valorVenda': double.parse(valorAjustadoVenda),
        'lucro': lucro.toString(),
        'quantCompra': int.parse(quantCompra),
        'unidade': unidade,
        'quantVenda': int.parse(quantVenda),
        'validade': validade.toIso8601String(),
        'estoqueSeguranca': int.parse(estoqueSeguranca),
        'estoqueId': widget.estoqueId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  void _calculoLucro() {
    double? valorCompra = double.tryParse(_controladorValorCompra.text);
    double? valorVenda = double.tryParse(_controladorValorVenda.text);

    if (valorCompra != null && valorVenda != null) {
      setState(() {
        _lucro = valorVenda - valorCompra;
      });
    } else {
      setState(() {
        _lucro = null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _controladorValorCompra.addListener(_calculoLucro);
    _controladorValorVenda.addListener(_calculoLucro);
  }

  @override
  void dispose() {
    _controladorValorCompra.removeListener(_calculoLucro);
    _controladorValorVenda.removeListener(_calculoLucro);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(
        title: 'Criar Produto',
      ),
      body: SingleChildScrollView(
        child: ModBody(children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Form(
              key: _chaveForm,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                        controller: _controladorNome,
                        decoration: const InputDecoration(
                          filled: true,
                          fillColor: Cores.amarelo,
                          labelText: "Nome do produto",
                          labelStyle: TextStyle(fontSize: 20),
                          enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Cores.laranja)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Insira o nome do produto';
                          }
                          return null;
                        }),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _controladorValorCompra,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: Cores.amarelo,
                        labelText: "Valor de Compra",
                        labelStyle: TextStyle(fontSize: 20),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Cores.laranja)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Insira o valor de compra';
                        }

                        return null;
                      },
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _controladorValorVenda,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: Cores.amarelo,
                        labelText: "Valor de Venda",
                        labelStyle: TextStyle(fontSize: 20),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Cores.laranja)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Insira o valor de venda';
                        }

                        return null;
                      },
                      onChanged: (value) {},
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
                    Row(children: [
                      Expanded(
                        flex: 5,
                        child: TextFormField(
                            controller: _controladorQuantidadeCompra,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              filled: true,
                              fillColor: Cores.amarelo,
                              labelText: "Quantidade de Compra",
                              labelStyle: TextStyle(fontSize: 20),
                              enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Cores.laranja)),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Insira a quantidade de compra';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Insira um número válido';
                              }
                              return null;
                            }),
                      ),
                      Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            value: _unidadeProduto,
                            items: ['Caixas', 'Quilos', 'Garrafas', 'Unidades']
                                .map((String unidade) {
                              return DropdownMenuItem<String>(
                                child: Text(unidade),
                                value: unidade,
                              );
                            }).toList(),
                            onChanged: (String? novaUnidade) {
                              setState(() {
                                _unidadeProduto = novaUnidade;
                              });
                            },
                            decoration: const InputDecoration(
                              filled: true,
                              fillColor: Cores.amarelo,
                              labelText: "Unidade",
                              labelStyle: TextStyle(fontSize: 20),
                              enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(color: Cores.laranja)),
                            ),
                            validator: (value) {
                              if (value == null) {
                                return 'Selecione a unidade de medida';
                              }
                              return null;
                            },
                          )),
                    ]),
                    const SizedBox(height: 15),
                    TextFormField(
                        controller: _controladorQuantidadeVenda,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          filled: true,
                          fillColor: Cores.amarelo,
                          labelText: "Quantidade de Venda",
                          labelStyle: TextStyle(fontSize: 20),
                          enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Cores.laranja)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Insira a quantidade de venda';
                          }
                          final quantVenda = int.tryParse(value);
                          final quantCompra =
                              int.tryParse(_controladorQuantidadeCompra.text);
                          if (quantVenda == null || quantVenda < 0) {
                            return 'Insira uma quantidade válida';
                          }
                          if (quantCompra != null && quantVenda > quantCompra) {
                            return 'A quantidade de venda precisa ser menor';
                          }
                          return null;
                        }),
                    const SizedBox(height: 15),
                    TextFormField(
                        controller: _controladorEstoqueSeguranca,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          filled: true,
                          fillColor: Cores.amarelo,
                          labelText: "Estoque de Segurança",
                          labelStyle: TextStyle(fontSize: 20),
                          enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Cores.laranja)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Insira o estoque de segurança do produto';
                          }
                          final estoqueSeguranca = int.tryParse(value);
                          final quantCompra =
                              int.tryParse(_controladorQuantidadeCompra.text);
                          if (estoqueSeguranca == null ||
                              estoqueSeguranca < 0) {
                            return 'Insira um valor válido';
                          }
                          if (quantCompra != null &&
                              estoqueSeguranca > quantCompra) {
                            return 'O estoque de segurança precisa ser menor';
                          }
                          return null;
                        }),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Cores.amarelo),
                          onPressed: _selecionarValidade,
                          child: const Text(
                            'Selecionar validade',
                            style: TextStyle(color: Colors.black, fontSize: 17),
                          ),
                        ),
                        Text(DateFormat('dd/MM/yyyy').format(_escolherValidade),
                            style: const TextStyle(
                              fontSize: 20,
                            )),
                      ],
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Cores.amarelo),
                      onPressed: () async {
                        if (_chaveForm.currentState!.validate()) {
                          String valorAjustadoCompra =
                              _controladorValorCompra.text.replaceAll(',', '.');
                          String valorAjustadoVenda =
                              _controladorValorVenda.text.replaceAll(',', '.');

                          await inserirProduto(
                              _controladorNome.text,
                              valorAjustadoCompra,
                              valorAjustadoVenda,
                              _lucro ?? 0.0,
                              _controladorQuantidadeCompra.text,
                              _unidadeProduto ?? "N/A",
                              _controladorQuantidadeVenda.text,
                              _escolherValidade,
                              _controladorEstoqueSeguranca.text);
                          Navigator.pop(context);
                        }
                      },
                      icon: const Icon(
                        Icons.save,
                        color: Colors.black,
                      ),
                      label: const Text(
                        "Salvar Produto",
                        style: TextStyle(color: Colors.black, fontSize: 17),
                      ),
                    )
                  ]),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }
}
