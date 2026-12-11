import 'package:material_ui/material_ui.dart';
import '../models/livro.dart';
import '../models/fanfic.dart';

class TelaEstatisticas extends StatelessWidget {
  final List<Livro> listaLivros;
  final List<Fanfic> listaFanfics;
  const TelaEstatisticas({
    super.key,
    required this.listaLivros,
    required this.listaFanfics,
  });
  String normalizarStatus(String status) {
    return status
        .trim()
        .toLowerCase()
        .replaceAll('í', 'i')
        .replaceAll('ã', 'a');
  }
  int contarStatus(List<dynamic> itens, String status) {
    return itens.where((item) {
      return normalizarStatus(item.statusLeitura) ==
          normalizarStatus(status);
    }).length;
  }

  Widget construirLinhaStatus(String nome, int quantidade) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(nome),
          Text(
            quantidade.toString(),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  Widget construirCardEstatisticas({
    required String titulo,
    required IconData icone,
    required int total,
    required List<dynamic> itens,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 24),
                const SizedBox(width: 10),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$total',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Total cadastrado',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            construirLinhaStatus(
              'Em andamento',
              contarStatus(itens, 'Em andamento'),
            ),
            construirLinhaStatus(
              'Abandonados',
              contarStatus(itens, 'Abandonado'),
            ),
            construirLinhaStatus(
              'Concluídos',
              contarStatus(itens, 'Concluído'),
            ),
            construirLinhaStatus(
              'Não iniciados',
              contarStatus(itens, 'Não iniciado'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalLivros = listaLivros.length;
    final totalFanfics = listaFanfics.length;
    final totalLeituras = totalLivros + totalFanfics;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estatísticas'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final larguraCard = constraints.maxWidth >= 700
                ? (constraints.maxWidth - 16) / 2
                : constraints.maxWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.library_books,
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total de leituras cadastradas',
                                style: TextStyle(
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '$totalLeituras',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$totalLivros livros e '
                                '$totalFanfics fanfics',
                                style: const TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: larguraCard,
                      child: construirCardEstatisticas(
                        titulo: 'Livros',
                        icone: Icons.menu_book,
                        total: totalLivros,
                        itens: listaLivros,
                      ),
                    ),
                    SizedBox(
                      width: larguraCard,
                      child: construirCardEstatisticas(
                        titulo: 'Fanfics',
                        icone: Icons.auto_stories,
                        total: totalFanfics,
                        itens: listaFanfics,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
