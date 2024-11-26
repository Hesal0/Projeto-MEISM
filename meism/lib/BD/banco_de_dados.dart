import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class BDProvedor {
  static final BDProvedor instance = BDProvedor._inicializar();

  static Database? _bancoDeDados;

  BDProvedor._inicializar();

  Future<Database> get bancoDeDados async {
    if (_bancoDeDados != null) return _bancoDeDados!;
    _bancoDeDados = await _iniciarBD('estoquesProdutos.db');
    return _bancoDeDados!;
  }

  Future<Database> _iniciarBD(String caminhoArquivo) async {
    final caminhoBD = await getDatabasesPath();
    final caminho = join(caminhoBD, caminhoArquivo);

    //await apagarBancoDeDados();

    return await openDatabase(caminho, version: 1, onCreate: _criarBD);
  }

  Future _criarBD(Database bd, int versao) async {
    await bd.execute('''CREATE TABLE estoques(
    id INTEGER PRIMARY KEY,
    nome TEXT,
    quantCompra INTEGER,
    quantVenda INTEGER,
    valorTotalCompra DECIMAL,
    valorTotalVenda DECIMAL,
    tiposProduto INTEGER
    )''');

    await bd.execute('''CREATE TABLE produtos(
    id INTEGER PRIMARY KEY,
    nome TEXT,
    valorCompra DECIMAL,
    valorVenda DECIMAL,
    quantCompra INTEGER,
    unidade TEXT,
    quantVenda INTEGER,
    validade TEXT,
    lucro DECIMAL,
    estoqueSeguranca INTEGER,
    estoqueId INTEGER,
    FOREIGN KEY(estoqueId) REFERENCES  estoques(id))''');
  }

  /*Future<void> apagarBancoDeDados() async {
    final caminhoBD = await getDatabasesPath();
    final caminho = join(caminhoBD, 'estoquesProdutos.db');

    await deleteDatabase(caminho);
  }

  Future<void> resetarBancoDeDados() async {
    await apagarBancoDeDados();
    _bancoDeDados = await _iniciarBD('estoquesProdutos.db');
  }*/
}
