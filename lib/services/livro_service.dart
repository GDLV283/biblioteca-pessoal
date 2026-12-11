import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../models/livro.dart';

class LivroService {
  Box get _caixa => Hive.box('livros');

  List<Livro> buscarLivros() {
    return _caixa.values.map((valor) {
      return Livro.fromMap(
        Map<String, dynamic>.from(valor as Map),
      );
    }).toList();
  }
  Future<void> salvarLivro(Livro livro) async {
    await _caixa.put(livro.id.toString(), livro.toMap());
  }
  Future<void> editarLivro(Livro livro) async {
    await _caixa.put(livro.id.toString(), livro.toMap());
  }
  Future<void> excluirLivro(int id) async {
    await _caixa.delete(id.toString());
  }
}