import 'package:material_ui/material_ui.dart';
import '../models/livro.dart';
import '../services/notificacao_service.dart';


class TelaDetalhesLivros extends StatefulWidget {
  final Livro livro;
  final Future<void> Function(Livro livro) onSalvar;
  final Future<void> Function(Livro livro) onExcluir;

  const TelaDetalhesLivros({
    super.key,
    required this.livro,
    required this.onSalvar,
    required this.onExcluir,
  });

  @override
  State<TelaDetalhesLivros> createState() => _TelaDetalhesLivrosState();
}

class _TelaDetalhesLivrosState extends State<TelaDetalhesLivros> {
  late Livro livroAtual;
  late TextEditingController nomeController;
  late TextEditingController autorController;
  late TextEditingController categoriaController;
  late TextEditingController linguagemController;
  late TextEditingController sinopseController;
  late TextEditingController totalPaginasController;
  late TextEditingController paginasLidasController;
  late TextEditingController thumbController;
  late String statusSelecionado;
  late DateTime ultimaVisualizacao;
  bool modoEdicao = false;
  bool salvando = false;

  @override
  void initState() {
    super.initState();
    livroAtual = widget.livro;
    inicializarCampos();
  }

  void inicializarCampos() {
    nomeController = TextEditingController(text: livroAtual.nome);
    autorController = TextEditingController(
      text: livroAtual.autor.join(', '),
    );
    categoriaController = TextEditingController(
      text: livroAtual.categoria.join(', '),
    );
    linguagemController = TextEditingController(
      text: livroAtual.linguagem,
    );
    sinopseController = TextEditingController(
      text: livroAtual.sinopse,
    );
    totalPaginasController = TextEditingController(
      text: livroAtual.totalPaginas?.toString() ?? '',
    );
    paginasLidasController = TextEditingController(
      text: livroAtual.paginasLidas.toString(),
    );
    thumbController = TextEditingController(
      text: livroAtual.thumb ?? '',
    );
    statusSelecionado = livroAtual.statusLeitura;
    ultimaVisualizacao = DateTime.fromMillisecondsSinceEpoch(
      livroAtual.ultVerificacao,
    );
  }

  Future<void> atualizarProgresso(int novasPaginas) async {
    final total = livroAtual.totalPaginas;
    if (novasPaginas < 0 || (total != null && novasPaginas > total)) {
      paginasLidasController.text = livroAtual.paginasLidas.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O número de páginas informado é inválido.'),
        ),
      );
      return;
    }

    final foiAbandonado = livroAtual.statusLeitura == 'Abandonado';
    final estavaConcluido = livroAtual.statusLeitura == 'Concluído';
    final mudouProgresso = novasPaginas > livroAtual.paginasLidas;
    String novoStatus;
    if (total != null && novasPaginas == total) {
      novoStatus = 'Concluído';
    } else if (foiAbandonado && !mudouProgresso) {
      novoStatus = 'Abandonado';
    } else if (novasPaginas == 0) {
      novoStatus = 'Não iniciado';
    } else {
      novoStatus = 'Em andamento';
    }
    final livroAtualizado = Livro(
      id: livroAtual.id,
      nome: livroAtual.nome,
      autor: livroAtual.autor,
      sinopse: livroAtual.sinopse,
      thumb: livroAtual.thumb,
      categoria: livroAtual.categoria,
      linguagem: livroAtual.linguagem,
      totalPaginas: livroAtual.totalPaginas,
      paginasLidas: novasPaginas,
      statusLeitura: novoStatus,
      ultVerificacao: DateTime.now().millisecondsSinceEpoch,
    );
    setState(() => salvando = true);
    try {
      await widget.onSalvar(livroAtualizado);
      if (!mounted) return;
      setState(() {
        livroAtual = livroAtualizado;
        paginasLidasController.text = novasPaginas.toString();
        statusSelecionado = novoStatus;
        ultimaVisualizacao = DateTime.fromMillisecondsSinceEpoch(livroAtualizado.ultVerificacao,);
      });
      try {
        if (foiAbandonado && novoStatus == 'Em andamento') {
          await NotificacaoService.leituraRetomada(livroAtualizado.nome);
        }

        if (!estavaConcluido && novoStatus == 'Concluído') {
          await NotificacaoService.leituraConcluida(livroAtualizado.nome);
        }
      } catch (e) {
        debugPrint('Erro ao enviar notificação do livro: $e');
      }
      if (!estavaConcluido && novoStatus == 'Concluído') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Leitura concluída!'),
          ),
        );
      }
      if (foiAbandonado && novoStatus == 'Em andamento') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Status alterado de Abandonado para Em andamento.',
            ),
          ),
        );
      } else if (foiAbandonado && novoStatus == 'Concluído') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Leitura concluída!'),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Erro ao atualizar progresso do livro: $e');
      debugPrint('$stackTrace');
      if (!mounted) return;
      paginasLidasController.text = livroAtual.paginasLidas.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível atualizar o progresso.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => salvando = false);
      }
    }
  }

  
  Future<void> voltarALer() async {
    if (salvando) return;

    await atualizarProgresso(livroAtual.paginasLidas + 1);
  }


  void alterarProgresso(int quantidade) {
    final atual = int.tryParse(paginasLidasController.text) ?? 0;
    final novoProgresso = atual + quantidade;
    atualizarProgresso(novoProgresso);
  }

  @override
  void dispose() {
    nomeController.dispose();
    autorController.dispose();
    categoriaController.dispose();
    linguagemController.dispose();
    sinopseController.dispose();
    totalPaginasController.dispose();
    paginasLidasController.dispose();
    thumbController.dispose();
    super.dispose();
  }

  void alterarStatus(String? novoStatus) {
    if (novoStatus == null) return;
    setState(() {
      statusSelecionado = novoStatus;
      final total = int.tryParse(totalPaginasController.text);

      if (novoStatus == 'Não iniciado') {
        paginasLidasController.text = '0';
      } else if (novoStatus == 'Em andamento') {
        final atual = int.tryParse(paginasLidasController.text) ?? 0;
        if (atual == 0) {
          paginasLidasController.text = '1';
        }
      } else if (novoStatus == 'Concluído') {
        if (total != null) {
          paginasLidasController.text = total.toString();
        }
      }
    });
  }

  Future<void> selecionarUltimaVisualizacao() async {
    final data = await showDatePicker(
      context: context,
      initialDate: ultimaVisualizacao,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Última visualização',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );
    if (data != null) {
      setState(() {
        ultimaVisualizacao = data;
      });
    }
  }

  String formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  void cancelarEdicao() {
    setState(() {
      livroAtual = widget.livro;
      modoEdicao = false;
      inicializarCampos();
    });
  }

  Future<void> salvarEdicao() async {
    final nome = nomeController.text.trim();
    final totalTexto = totalPaginasController.text.trim();
    final total = totalTexto.isEmpty ? null : int.tryParse(totalTexto);
    final paginas = int.tryParse(paginasLidasController.text.trim());
    final agora = DateTime.now();
    final semVisualizacao = agora.difference(ultimaVisualizacao).inDays;
    String novoStatus = statusSelecionado;
    if (novoStatus != 'Concluído' && semVisualizacao >= 7) {
      novoStatus = 'Abandonado';
    }

    if (nome.isEmpty || paginas == null ||
        (totalTexto.isNotEmpty && (total == null || total <= 0))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Confira o título e os valores de páginas.'),
        ),
      );
      return;
    }
    if (paginas < 0 || (total != null && paginas > total)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O número de páginas lidas é inválido.'),
        ),
      );
      return;
    }
    if (statusSelecionado == 'Concluído' && total == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o total de páginas para concluir o livro.'),
        ),
      );
      return;
    }
    if (statusSelecionado == 'Concluído' && total != null &&
        paginas != total) {
      paginasLidasController.text = total.toString();
    }

    final livroAtualizado = Livro(
      id: livroAtual.id,
      nome: nome,
      autor: autorController.text
          .split(',')
          .map((autor) => autor.trim())
          .where((autor) => autor.isNotEmpty)
          .toList(),
      sinopse: sinopseController.text.trim(),
      thumb: thumbController.text.trim().isEmpty ? null : thumbController.text.trim(),
      categoria: categoriaController.text
          .split(',')
          .map((categoria) => categoria.trim())
          .where((categoria) => categoria.isNotEmpty)
          .toList(),
      linguagem: linguagemController.text.trim(),
      totalPaginas: total,
      paginasLidas: int.parse(paginasLidasController.text),
      statusLeitura: novoStatus,
      ultVerificacao: ultimaVisualizacao.millisecondsSinceEpoch,
    );
    setState(() => salvando = true);
    try {
      await widget.onSalvar(livroAtualizado);
      if (!mounted) return;
      setState(() {
        livroAtual = livroAtualizado;
        modoEdicao = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Livro atualizado com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o livro.')),
      );
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  Future<void> confirmarExclusao() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir livro'),
        content: Text('Deseja realmente excluir "${livroAtual.nome}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await widget.onExcluir(livroAtual);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível excluir o livro.')),
      );
    }
  }

  Widget controleProgressoLivros() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Páginas lidas',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: salvando || livroAtual.paginasLidas <= 0
                      ? null : () => alterarProgresso(-1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                SizedBox(
                  width: 75,
                  child: TextField(
                    controller: paginasLidasController,
                    enabled: !salvando,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (valor) {
                      final paginas = int.tryParse(valor);
                      if (paginas != null) {
                        atualizarProgresso(paginas);
                      } else {
                        paginasLidasController.text = livroAtual.paginasLidas.toString();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '/ ${livroAtual.totalPaginas ?? "?"}',
                  style: const TextStyle(fontSize: 16),
                ),
                IconButton(
                  onPressed: salvando ||
                          (livroAtual.totalPaginas != null && livroAtual.paginasLidas >= livroAtual.totalPaginas!)
                      ? null : () => alterarProgresso(1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget informacao(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(valor.isEmpty ? 'Não informado' : valor),
        ],
      ),
    );
  }

  Widget campo(String titulo, TextEditingController controller,
      {int linhas = 1, TextInputType? tipo}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: linhas,
        keyboardType: tipo,
        decoration: InputDecoration(
          labelText: titulo,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do livro'),
        actions: [
          if (!modoEdicao)
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => modoEdicao = true),
            ),
          if (modoEdicao)
            IconButton(
              tooltip: 'Cancelar edição',
              icon: const Icon(Icons.close),
              onPressed: salvando ? null : cancelarEdicao,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!modoEdicao && livroAtual.thumb != null && livroAtual.thumb!.trim().isNotEmpty)
              Center(
                child: Image.network(
                  livroAtual.thumb!,
                  height: 220,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.book, size: 100),
                ),
              ),
            const SizedBox(height: 16),
            if (modoEdicao) ...[
              campo('Título', nomeController),
              campo('Autor(es), separados por vírgula', autorController),
              campo('Categoria', categoriaController),
              campo('Idioma', linguagemController),
              campo('Sinopse', sinopseController, linhas: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: thumbController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL da capa',
                    hintText: 'https://...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              campo(
                'Total de páginas',
                totalPaginasController,
                tipo: TextInputType.number,
              ),
              campo(
                'Páginas lidas',
                paginasLidasController,
                tipo: TextInputType.number,
              ),
              DropdownButtonFormField<String>(
                value: statusSelecionado,
                decoration: const InputDecoration(
                  labelText: 'Status de leitura',
                  border: OutlineInputBorder(),
                ),
                items: [
                  'Não iniciado',
                  'Em andamento',
                  'Concluído',
                  'Abandonado',
                ].map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: alterarStatus,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: selecionarUltimaVisualizacao,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  'Última visualização: ${formatarData(ultimaVisualizacao)}',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: salvando ? null : salvarEdicao,
                  icon: const Icon(Icons.save),
                  label: Text(salvando ? 'Salvando...' : 'Salvar alterações'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: salvando ? null : confirmarExclusao,
                  icon: const Icon(Icons.delete),
                  label: const Text('Excluir livro'),
                ),
              ),
            ] else ...[
              Center(
                child: Text(
                  livroAtual.nome,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      informacao('Autor(es)', livroAtual.autor.join(', ')),
                      informacao('Categoria', livroAtual.categoria.join(', ')),
                      informacao('Idioma', livroAtual.linguagem),
                      informacao('Sinopse', livroAtual.sinopse),
                      controleProgressoLivros(),
                      informacao('Status de leitura', livroAtual.statusLeitura),
                      informacao(
                        'Última visualização',
                        formatarData(DateTime.fromMillisecondsSinceEpoch(
                          livroAtual.ultVerificacao,
                        )),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (livroAtual.statusLeitura == 'Abandonado')
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: salvando ? null : voltarALer,
                    icon: const Icon(Icons.menu_book),
                    label: const Text('Voltei a ler'),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: confirmarExclusao,
                  icon: const Icon(Icons.delete),
                  label: const Text('Excluir livro'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
