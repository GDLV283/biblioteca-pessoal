import 'package:material_ui/material_ui.dart';
import 'package:biblioteca_pessoal/widgets/item_fanfic.dart';
import '../models/fanfic.dart';

class ListaFanfics extends StatelessWidget {
  final List<Fanfic> fanfics;
  const ListaFanfics({super.key, required this.fanfics});

  @override
  Widget build(BuildContext context) {
    if (fanfics.isEmpty) {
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
                  'Nenhuma fanfic cadastrado',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Suas fanfics adicionadas aparecerão aqui',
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
        itemCount: fanfics.length,
        itemBuilder: (context, indice){
          return ItemFanfic(fanfic: fanfics[indice]);
        },        
    );
  }
}

