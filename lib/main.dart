import 'package:material_ui/material_ui.dart';
import 'screens/tela_inicio.dart';
import 'services/banco_dados.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await BancoDados.inicializar();

  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});
  

  @override
  Widget build(BuildContext context) {    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Estante particular',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),
      home: const TelaInicio(),
      
    );
  }
}
