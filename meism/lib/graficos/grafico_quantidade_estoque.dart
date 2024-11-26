import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:meism/design/componentes_tela/modelo_appbar.dart';
import 'package:meism/design/componentes_tela/modelo_body.dart';
import 'package:meism/design/componentes_tela/modelo_botappbar.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:math' as Math;

class GraficoQuantidadeEstoque extends StatefulWidget {
  final int estoqueId;

  const GraficoQuantidadeEstoque({required this.estoqueId});

  @override
  _GraficoQuantidadeEstoque createState() => _GraficoQuantidadeEstoque();
}

class _GraficoQuantidadeEstoque extends State<GraficoQuantidadeEstoque> {
  List<PieChartSectionData> _graficoQuantidade = [];
  List<PieChartSectionData> _graficoValor = [];
  final List<Map<String, dynamic>> _legenda = [];
  int touchedIndex = -1;
  String produtoNome = '';
  int quantidadeAtual = 0;
  double valorVenda = 0.0;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final produtos = await chamarProdutos(widget.estoqueId);

    setState(() {
      _graficoQuantidade.clear();
      _graficoValor.clear();
      _legenda.clear();

      for (var produto in produtos) {
        final quantidadeAtual = produto['quantCompra'] - produto['quantVenda'];
        final valorVenda = produto['valorVenda'] ?? 0.0;
        final valorProporcional = quantidadeAtual * valorVenda;

        if (quantidadeAtual > 0 && valorVenda > 0) {
          final corProduto = _gerarCorAleatoria();
          _legenda.add({
            'nome': produto['nome'],
            'cor': corProduto,
            'valorProporcional': valorProporcional,
          });

          _graficoQuantidade.add(PieChartSectionData(
              value: quantidadeAtual.toDouble(),
              title: quantidadeAtual.toString(),
              color: corProduto,
              radius: 50,
              titleStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
              titlePositionPercentageOffset: 1.1));

          _graficoValor.add(PieChartSectionData(
            value: valorProporcional.toDouble(),
            color: corProduto,
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            titlePositionPercentageOffset: 1.1,
          ));
        }
      }
    });
  }

  Future<List<Map<String, dynamic>>> chamarProdutos(int EstoqueId) async {
    final caminhoBD = await getDatabasesPath();
    final caminho = join(caminhoBD, 'estoquesProdutos.db');
    final bd = await openDatabase(caminho);

    return await bd.query('produtos',
        columns: ['nome', 'quantCompra', 'quantVenda', 'valorVenda'],
        where: 'estoqueId = ?',
        whereArgs: [EstoqueId]);
  }

  Color _gerarCorAleatoria() {
    int r = (Math.Random().nextInt(156) + 100);
    int g = (Math.Random().nextInt(156) + 100);
    int b = (Math.Random().nextInt(156) + 100);
    return Color.fromARGB(255, r, g, b);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ModAppBar(title: 'Gráficos'),
      body: ModBody(children: [
        Expanded(
          child: Center(
            child: _graficoQuantidade.isEmpty && _graficoValor.isEmpty
                ? const CircularProgressIndicator()
                : Column(
                    children: [
                      const Text(
                        'Quantidade Atual',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: PieChart(PieChartData(
                            sections: _realcarGrafico(_graficoQuantidade),
                            centerSpaceRadius: 50,
                            sectionsSpace: 2,
                            pieTouchData: PieTouchData(touchCallback:
                                (FlTouchEvent event,
                                    PieTouchResponse? pieTouchResponse) {
                              _atualizarInformacoes(pieTouchResponse);
                            }))),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Valor de Venda',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                          child: PieChart(PieChartData(
                              sections: _realcarGrafico(_graficoValor),
                              centerSpaceRadius: 50,
                              sectionsSpace: 2,
                              pieTouchData: PieTouchData(touchCallback:
                                  (FlTouchEvent event,
                                      PieTouchResponse? pieTouchResponse) {
                                _atualizarInformacoes(pieTouchResponse);
                              })))),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _legenda
                              .map((item) => Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: item['cor']),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item['nome'],
                                        style: const TextStyle(fontSize: 16),
                                      )
                                    ],
                                  ))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
          ),
        )
      ]),
      bottomNavigationBar: const ModBotAppBar(),
    );
  }

  void _atualizarInformacoes(PieTouchResponse? pieTouchResponse) {
    setState(() {
      if (pieTouchResponse == null || pieTouchResponse.touchedSection == null) {
        touchedIndex = -1;
        produtoNome = '';
        quantidadeAtual = 0;
        valorVenda = 0.0;
        return;
      }

      touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;

      if (touchedIndex >= 0 && touchedIndex < _legenda.length) {
        final produto = _legenda[touchedIndex];
        produtoNome = produto['nome'] ?? '';
        quantidadeAtual = produto['valorProporcional']?.toInt() ?? 0;
        valorVenda = produto['valorProporcional']?.toDouble() ?? 0.0;
      }
    });
  }

  List<PieChartSectionData> _realcarGrafico(
      List<PieChartSectionData> partesGrafico) {
    return List.generate(partesGrafico.length, (i) {
      final isTouched = i == touchedIndex;
      final fontSize = isTouched ? 25.0 : 16.0;
      final radius = isTouched ? 65.0 : 50.0;

      return PieChartSectionData(
          color: partesGrafico[i].color,
          value: partesGrafico[i].value,
          title: partesGrafico[i].title,
          radius: radius,
          titleStyle: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: partesGrafico[i].titleStyle!.color ?? Colors.black,
          ));
    });
  }
}
