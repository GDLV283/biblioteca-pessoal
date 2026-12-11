import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../models/fanfic.dart';

class FanficService {
  Box get _caixa => Hive.box('fanfics');

  List<Fanfic> buscarFanfics() {
    return _caixa.values.map((valor) {
      return Fanfic.fromMap(
        Map<String, dynamic>.from(valor as Map),
      );
    }).toList();
  }
  Future<void> salvarFanfic(Fanfic fanfic) async {
    await _caixa.put(fanfic.id.toString(), fanfic.toMap());
  }
  Future<void> editarFanfic(Fanfic fanfic) async {
    await _caixa.put(fanfic.id.toString(), fanfic.toMap());
  }
  Future<void> excluirFanfic(int id) async {
    await _caixa.delete(id.toString());
  }
}