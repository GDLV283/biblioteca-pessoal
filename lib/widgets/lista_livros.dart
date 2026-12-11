import 'package:material_ui/material_ui.dart';
import '../models/livro.dart';
import 'item_livro.dart';

class ListaLivros extends StatelessWidget {
  final List<Livro> livros;
  const ListaLivros({super.key, required this.livros, });

  @override
  Widget build(BuildContext context) {
    if (livros.isEmpty) {
      return const Center(
        child: Card(
          elevation: 2,
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.book,
                  size: 48,
                  color: Colors.grey,
                ),
                SizedBox(height: 12),
                Text(
                  'Nenhum livro cadastrado',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Seus livros adicionados aparecerão aqui',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
        itemCount: livros.length,
        itemBuilder: (context, indice){
          return ItemLivro(livro: livros[indice]); 
        },        
    );
  }
}

