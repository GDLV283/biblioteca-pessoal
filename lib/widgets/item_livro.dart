import 'package:material_ui/material_ui.dart';
import '../models/livro.dart';
class ItemLivro extends StatelessWidget {
  final Livro livro;
  final VoidCallback? onTap;
  const ItemLivro({
    super.key,
    required this.livro,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 90,
                height: 135,
                child: livro.thumb != null &&
                        livro.thumb!.trim().isNotEmpty
                    ? Image.network(
                        livro.thumb!,
                        fit: BoxFit.contain,
                        errorBuilder: (context, erro, stackTrace) {
                          return const Icon(
                            Icons.broken_image,
                            size: 45,
                          );
                        },
                      )
                    : const Icon(
                        Icons.menu_book,
                        size: 55,
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    livro.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Autor: ${livro.autor.join(", ")}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Categoria: ${livro.categoria.join(", ")}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Páginas: ${livro.paginasLidas}/${livro.totalPaginas ?? "?"}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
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
          ],
        ),
      ),
    );
  }
}
