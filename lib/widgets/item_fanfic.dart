import 'package:material_ui/material_ui.dart';
import '../models/fanfic.dart';

class ItemFanfic extends StatelessWidget {
  final Fanfic fanfic;
  final VoidCallback? onTap;
  const ItemFanfic({
    super.key,
    required this.fanfic,
    this.onTap,
  });

  IconData iconeDaFanfic(String chave) {
  switch (chave) {
    case 'favorite':
      return Icons.favorite;
    case 'auto-awesome':
      return Icons.auto_awesome;
    case 'science':
      return Icons.science;
    case 'public':
      return Icons.public;
    case 'auto-stories':
    default:
      return Icons.auto_stories;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Icon(
                iconeDaFanfic(fanfic.icone),
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              fanfic.nome,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Autor: ${fanfic.autor.join(", ")}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Fandom: ${fanfic.fandom.join(", ")}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text('Capítulos: ${fanfic.capsLidos}/${fanfic.totalCaps ?? "?"}'),
            Text('Palavras: ${fanfic.numPalavras}'),
            const Spacer(),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onTap,
                child: const Text('Ver detalhes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}