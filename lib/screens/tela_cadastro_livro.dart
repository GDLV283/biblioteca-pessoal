import 'package:material_ui/material_ui.dart';
import '../widgets/tags.dart';
import '../models/livro.dart';

class TelaCadastroLivro extends StatefulWidget {
  final Future<void> Function(Livro) onSalvar;

  const TelaCadastroLivro({
    super.key,
    required this.onSalvar,
  });

  @override
  State<TelaCadastroLivro> createState() => _TelaCadastroLivroState();
}

class _TelaCadastroLivroState extends State<TelaCadastroLivro> {
  final _formKey = GlobalKey<FormState>();
  final nomeController = TextEditingController();
  final sinopseController = TextEditingController();
  final linguagemController = TextEditingController();
  final paginasController = TextEditingController();
  final thumbController = TextEditingController();
  List<String> autores = [];
  List<String> categorias = [];
  String statusSelecionado = 'Não iniciado';
  bool salvando = false;

  @override
  void dispose() {
    nomeController.dispose();
    autores.clear();
    sinopseController.dispose();
    categorias.clear();
    linguagemController.dispose();
    paginasController.dispose();
    thumbController.dispose();
    super.dispose();
  }

  Future<void> salvarLivro() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => salvando = true);
    try {
      final livro = Livro(
        id: DateTime.now().microsecondsSinceEpoch,
        nome: nomeController.text.trim(),
        autor: List<String>.from(autores),
        sinopse: sinopseController.text.trim(),
        categoria: List<String>.from(categorias),
        linguagem: linguagemController.text.trim(),
        totalPaginas: int.tryParse(paginasController.text),
        paginasLidas: statusSelecionado == 'Em andamento' ? 1 : statusSelecionado == 'Concluído'
          ? (int.tryParse(paginasController.text) ?? 0) : 0,
        statusLeitura: statusSelecionado,
        ultVerificacao: DateTime.now().millisecondsSinceEpoch,
        thumb: thumbController.text.trim().isEmpty
          ? null : thumbController.text.trim(),
      );
      await widget.onSalvar(livro);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Livro cadastrado com sucesso!'),
        ),
      );
      _formKey.currentState!.reset();
      setState(() {
        autores = [];
        categorias = [];
        statusSelecionado = 'Não iniciado';
      });
      nomeController.clear();
      sinopseController.clear();
      linguagemController.clear();
      paginasController.clear();
      thumbController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar o livro: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => salvando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          TextFormField(
            controller: nomeController,
            decoration: const InputDecoration(
              labelText: 'Nome do livro',
              border: OutlineInputBorder(),
            ),
            validator: (valor) =>
                valor == null || valor.trim().isEmpty
                    ? 'Informe o nome do livro'
                    : null,
          ),
          const SizedBox(height: 12),
          Tags(
            label: 'Autor(es)',
            valores: autores,
            hint: 'Digite um autor e pressione Enter',
            onChanged: (valores) {
              autores = valores;
            },
            validator: (valores) {
              if (valores == null || valores.isEmpty) {
                return 'Informe pelo menos um autor';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: sinopseController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Sinopse',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
            Tags(
              label: 'Categoria(s)',
              valores: categorias,
              onChanged: (valores) {
                categorias = valores;
              },
            ),
          const SizedBox(height: 12),
          TextFormField(
            controller: linguagemController,
            decoration: const InputDecoration(
              labelText: 'Idioma',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: paginasController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Total de páginas',
              border: OutlineInputBorder(),
            ),
            validator: (valor) {
              if (valor == null || valor.trim().isEmpty) {
                return 'Informe o total de páginas';
              }
              if (int.tryParse(valor) == null ||
                  int.parse(valor) <= 0) {
                return 'Informe um número válido';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: statusSelecionado,
            decoration: const InputDecoration(
              labelText: 'Status de leitura',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Não iniciado',
                child: Text('Não iniciado'),
              ),
              DropdownMenuItem(
                value: 'Em andamento',
                child: Text('Em andamento'),
              ),
              DropdownMenuItem(
                value: 'Concluído',
                child: Text('Concluído'),
              ),        
            ],
            onChanged: (valor) {
              if (valor != null) {
                setState(() {
                  statusSelecionado = valor;
                });
              }
            },
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: thumbController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'URL da capa (opcional)',
              hintText: 'https://...',
              border: OutlineInputBorder(),
            ),
          ),
          ElevatedButton(
            onPressed: salvando ? null : salvarLivro,
            child: salvando
                ? const CircularProgressIndicator()
                : const Text('Salvar livro'),
          ),
        ],
      ),
    );
  }
}
