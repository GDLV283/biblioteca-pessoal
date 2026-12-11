  import 'package:material_ui/material_ui.dart';
  import '../models/fanfic.dart';
  import '../widgets/tags.dart';

  class TelaCadastroFanfic extends StatefulWidget {
    final Future<void> Function(Fanfic) onSalvar;
    const TelaCadastroFanfic({
      super.key,
      required this.onSalvar,
    });

    @override
    State<TelaCadastroFanfic> createState() =>
        _TelaCadastroFanficState();
  }

  class _TelaCadastroFanficState extends State<TelaCadastroFanfic> {
    final _formKey = GlobalKey<FormState>();
    final linkController = TextEditingController();
    final nomeController = TextEditingController();
    final linguagemController = TextEditingController();
    final sinopseController = TextEditingController();
    final capitulosController = TextEditingController();
    final palavrasController = TextEditingController();
    List<String> autores = [];
    List<String> fandoms = [];
    List<String> categorias = [];
    String statusSelecionado = 'Não iniciado';
    String classificacaoSelecionada = 'Not Rated';
    bool salvando = false;
    DateTime? dataPublicacaoSelecionada;
    String iconeSelecionado = 'auto-stories';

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
    Future<void> selecionarDataPublicacao() async {
      final data = await showDatePicker(
        context: context,
        initialDate: dataPublicacaoSelecionada ?? DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        helpText: 'Selecione a data de publicação',
        cancelText: 'Cancelar',
        confirmText: 'Confirmar',
      );
      if (data != null) {
        setState(() {
          dataPublicacaoSelecionada = data;
        });
      }
    }

    @override
    void dispose() {
      linkController.dispose();
      nomeController.dispose();
      linguagemController.dispose();
      sinopseController.dispose();
      capitulosController.dispose();
      palavrasController.dispose();
      iconeSelecionado = 'auto-stories';
      super.dispose();
    }

    Future<void> salvarFanfic() async {
      if (!_formKey.currentState!.validate()) return;
      setState(() => salvando = true);
      try {
        final fanfic = Fanfic(
          id: DateTime.now().microsecondsSinceEpoch,
          link: linkController.text.trim().isEmpty 
          ? null : linkController.text.trim(),
          nome: nomeController.text.trim(),
          autor: List<String>.from(autores),
          fandom: List<String>.from(fandoms),
          classificacao: classificacaoSelecionada,
          categoria: List<String>.from(categorias),
          linguagem: linguagemController.text.trim(),
          sinopse: sinopseController.text.trim(),
          totalCaps: int.tryParse(capitulosController.text),
          capsLidos: statusSelecionado == 'Em andamento' ? 1 : statusSelecionado == 'Concluído'
            ? (int.tryParse(capitulosController.text) ?? 0) : 0,
          statusLeitura: statusSelecionado,
          dataPublicacao: dataPublicacaoSelecionada == null ? '' : '${dataPublicacaoSelecionada!.year}-'
            '${dataPublicacaoSelecionada!.month.toString().padLeft(2, '0')}-'
            '${dataPublicacaoSelecionada!.day.toString().padLeft(2, '0')}',
          numPalavras: int.tryParse(palavrasController.text) ?? 0,
          ultVerificacao: DateTime.now().millisecondsSinceEpoch,
          icone: iconeSelecionado,
        );
        await widget.onSalvar(fanfic);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fanfic cadastrada com sucesso!'),
          ),
        );

        _formKey.currentState!.reset();
        setState(() {
          autores = [];
          fandoms = [];
          categorias = [];
          dataPublicacaoSelecionada = null;
          classificacaoSelecionada = 'Not Rated';
          statusSelecionado = 'Não iniciado';
          iconeSelecionado = 'auto-stories';
        });
        linkController.clear();
        nomeController.clear();
        linguagemController.clear();
        sinopseController.clear();
        capitulosController.clear();
        palavrasController.clear();

      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar fanfic: $e'),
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
              controller: linkController,
              decoration: const InputDecoration(
                labelText: 'Link da fanfic (AO3, Fanfic.net, SpaceBattles, etc) (Opcional)',
                border: OutlineInputBorder(),
              ),              
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: nomeController,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: (valor) =>
                  valor == null || valor.trim().isEmpty
                      ? 'Informe o título'
                      : null,
            ),
            const SizedBox(height: 12),
            Tags(
              label: 'Autor(es)',
              valores: autores,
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
            Tags(
              label: 'Fandom(s)',
              valores: fandoms,
              onChanged: (valores) {
                fandoms = valores;
              },
            ),
            const SizedBox(height: 12),            
            const Text(
              'Classificação de conteúdo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            RadioGroup<String>(
              groupValue: classificacaoSelecionada,
              onChanged: (valor) {
                if (valor != null) {
                  setState(() {
                    classificacaoSelecionada = valor;
                  });
                }
              },
              child: const Column(
                children: [
                  RadioListTile<String>(
                    value: 'G',
                    title: Text('Livre para todos os públicos'),
                  ),
                  RadioListTile<String>(
                    value: 'T',
                    title: Text('Adolescentes e maiores'),
                  ),
                  RadioListTile<String>(
                    value: 'M',
                    title: Text('Conteúdo maduro'),
                  ),
                  RadioListTile<String>(
                    value: 'E',
                    title: Text('Conteúdo explícito (+18)'),
                  ),
                  RadioListTile<String>(
                    value: 'Not Rated',
                    title: Text('Não classificada'),
                  ),
                ],
              ),
            ),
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
              controller: sinopseController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Sinopse',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: selecionarDataPublicacao,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                dataPublicacaoSelecionada == null
                    ? 'Selecionar data de publicação (opcional)'
                    : 'Publicação: ${dataPublicacaoSelecionada!.day.toString().padLeft(2, '0')}/'
                      '${dataPublicacaoSelecionada!.month.toString().padLeft(2, '0')}/'
                      '${dataPublicacaoSelecionada!.year}',
              ),
            ),
            const SizedBox(height: 12),
            if (dataPublicacaoSelecionada != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    dataPublicacaoSelecionada = null;
                  });
                },
                child: const Text('Remover data'),
              ),
            TextFormField(
              controller: capitulosController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total de capítulos (opcional)',
                border: OutlineInputBorder(),
              ),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return null;
                }
                if (int.tryParse(valor) == null ||
                    int.parse(valor) < 0) {
                  return 'Informe um número válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: palavrasController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Número de palavras',
                border: OutlineInputBorder(),
              ),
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
            const SizedBox(height: 12),
            const Text(
              'Ícone da fanfic',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final opcao in [
                  'auto-stories',
                  'favorite',
                  'auto-awesome',
                  'science',
                  'public',
                ])
                  ChoiceChip(
                    label: Icon(
                      iconeDaFanfic(opcao),
                      size: 28,
                    ),
                    selected: iconeSelecionado == opcao,
                    onSelected: (selecionado) {
                      if (selecionado) {
                        setState(() {
                          iconeSelecionado = opcao;
                        });
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: salvando ? null : salvarFanfic,
              child: salvando
                  ? const CircularProgressIndicator()
                  : const Text('Salvar fanfic'),
            ),
          ],
        ),
      );
    }
  }
