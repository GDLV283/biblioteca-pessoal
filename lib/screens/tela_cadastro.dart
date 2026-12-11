import 'package:material_ui/material_ui.dart';
import '../models/fanfic.dart';
import '../models/livro.dart';
import 'tela_cadastro_fanfic.dart';
import 'tela_cadastro_livro.dart';

class TelaCadastro extends StatefulWidget {
  final Future<void> Function(Livro) onLivroSalvo;
  final Future<void> Function(Fanfic) onFanficSalva;
  const TelaCadastro({
    super.key,
    required this.onLivroSalvo,
    required this.onFanficSalva,
  });

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  String tipoSelecionado = 'Livro';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo cadastro'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        tipoSelecionado = 'Livro';
                      });
                    },
                    child: const Text('Livro'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        tipoSelecionado = 'Fanfic';
                      });
                    },
                    child: const Text('Fanfic'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: tipoSelecionado == 'Livro'
                  ? TelaCadastroLivro(
                      onSalvar: widget.onLivroSalvo,
                    )
                  : TelaCadastroFanfic(
                      onSalvar: widget.onFanficSalva,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}