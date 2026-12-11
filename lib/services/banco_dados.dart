import 'package:hive_ce_flutter/hive_ce_flutter.dart';

class BancoDados {
  static Future<void> inicializar() async {
    await Hive.initFlutter();

    await Hive.openBox('livros');
    await Hive.openBox('fanfics');
  }
}
