import 'package:material_ui/material_ui.dart';
import '../models/fanfic.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/notificacao_service.dart';


class TelaDetalhesFanfics extends StatefulWidget {
  final Fanfic fanfic;
  final Future<void> Function(Fanfic fanfic) onSalvar;
  final Future<void> Function(Fanfic fanfic) onExcluir;

  const TelaDetalhesFanfics({
    super.key,
    required this.fanfic,
    required this.onSalvar,
    required this.onExcluir,
  });

  @override
  State<TelaDetalhesFanfics> createState() => _TelaDetalhesFanficsState();
}

class _TelaDetalhesFanficsState extends State<TelaDetalhesFanfics> {
  late Fanfic fanficAtual;
  bool modoEdicao = false;
  bool salvando = false;
  late TextEditingController linkController;
  late TextEditingController nomeController;
  late TextEditingController autorController;
  late TextEditingController fandomController;
  late TextEditingController categoriaController;
  late TextEditingController linguagemController;
  late TextEditingController sinopseController;
  late TextEditingController totalCapsController;
  late TextEditingController capsLidosController;
  late TextEditingController palavrasController;
  late String statusSelecionado;
  late DateTime ultimaVisualizacao;
  late String classificacaoSelecionada;
  final List<String> classificacoes = [ 'G', 'T', 'M', 'E', 'Not Rated',];
  DateTime? dataPublicacaoSelecionada;
  late String iconeSelecionado;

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
  Future<void> abrirLinkFanfic() async {
  final link = fanficAtual.link?.trim();
  if (link == null || link.isEmpty) return;
  final uri = Uri.tryParse(link);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https')) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('O link informado não é válido.'),
      ),
    );
    return;
  }
  try {
    final abriu = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!abriu && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível abrir o link.'),
        ),
      );
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Erro ao tentar abrir o link.'),
      ),
    );
  }
  } 

  @override
  void initState() {
    super.initState();
    fanficAtual = widget.fanfic;
    inicializarCampos();
  }

  DateTime? interpretarDataPublicacao(String data) {
    if (data.isEmpty) return null;
    try {
      return DateTime.parse(data);
    } catch (_) {
      return null;
    }
  }

  void inicializarCampos() {
    linkController = TextEditingController(
      text: fanficAtual.link ?? '',
    );
    nomeController = TextEditingController(text: fanficAtual.nome);
    autorController = TextEditingController(
      text: fanficAtual.autor.join(', '),
    );
    fandomController = TextEditingController(
      text: fanficAtual.fandom.join(', '),
    );
    classificacaoSelecionada = classificacoes.contains(fanficAtual.classificacao) ? fanficAtual.classificacao! : 'Not Rated';
    categoriaController = TextEditingController(
      text: fanficAtual.categoria.join(', '),
    );
    linguagemController = TextEditingController(
      text: fanficAtual.linguagem,
    );
    sinopseController = TextEditingController(
      text: fanficAtual.sinopse,
    );
    totalCapsController = TextEditingController(
      text: fanficAtual.totalCaps?.toString() ?? '',
    );
    capsLidosController = TextEditingController(
      text: fanficAtual.capsLidos.toString(),
    );
    palavrasController = TextEditingController(
      text: fanficAtual.numPalavras.toString(),
    );
    statusSelecionado = fanficAtual.statusLeitura;
    ultimaVisualizacao = DateTime.fromMillisecondsSinceEpoch(
      fanficAtual.ultVerificacao,
    );
    dataPublicacaoSelecionada = interpretarDataPublicacao(fanficAtual.dataPublicacao);
    iconeSelecionado = ['auto-stories', 'favorite', 'auto-awesome', 'science', 'public',]
    .contains(fanficAtual.icone) ? fanficAtual.icone : 'auto-stories';

  }

  Future<void> atualizarProgresso(int novosCaps) async {
    final total = fanficAtual.totalCaps;
    if (novosCaps < 0 || (total != null && novosCaps > total)) {
      capsLidosController.text = fanficAtual.capsLidos.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O número de capítulos informado é inválido.'),
        ),
      );
      return;
    }

    final foiAbandonada = fanficAtual.statusLeitura == 'Abandonado';
    final estavaConcluida = fanficAtual.statusLeitura == 'Concluído';
    final mudouProgresso = novosCaps > fanficAtual.capsLidos;
    String novoStatus;
    if (total != null && novosCaps == total) {
      novoStatus = 'Concluído';
    } else if (foiAbandonada && !mudouProgresso) {
      novoStatus = 'Abandonado';
    } else if (novosCaps == 0) {
      novoStatus = 'Não iniciado';
    } else {
      novoStatus = 'Em andamento';
    }

    final fanficAtualizada = Fanfic(
      id: fanficAtual.id,
      link: fanficAtual.link,
      nome: fanficAtual.nome,
      autor: fanficAtual.autor,
      fandom: fanficAtual.fandom,
      classificacao: fanficAtual.classificacao,
      categoria: fanficAtual.categoria,
      linguagem: fanficAtual.linguagem,
      sinopse: fanficAtual.sinopse,
      capsLidos: novosCaps,
      totalCaps: fanficAtual.totalCaps,
      numPalavras: fanficAtual.numPalavras,
      dataPublicacao: fanficAtual.dataPublicacao,
      statusLeitura: novoStatus,
      ultVerificacao: DateTime.now().millisecondsSinceEpoch,
      icone: fanficAtual.icone,
    );
    setState(() => salvando = true);
    try {
      await widget.onSalvar(fanficAtualizada);
      if (!mounted) return;
      setState(() {
        fanficAtual = fanficAtualizada;
        capsLidosController.text = novosCaps.toString();
        statusSelecionado = novoStatus;
        ultimaVisualizacao = DateTime.fromMillisecondsSinceEpoch(fanficAtualizada.ultVerificacao,);
      });
      try {
        if (foiAbandonada && novoStatus == 'Em andamento') {
          await NotificacaoService.leituraRetomada(fanficAtualizada.nome);
        }
        if (!estavaConcluida && novoStatus == 'Concluído') {
          await NotificacaoService.leituraConcluida(fanficAtualizada.nome);
        }
      } catch (e) {
        debugPrint('Erro ao enviar notificação da fanfic: $e');
      }
      if (!estavaConcluida && novoStatus == 'Concluído') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Leitura concluída!'),
          ),
        );
      }

      if (foiAbandonada && novoStatus == 'Em andamento') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Status alterado de Abandonado para Em andamento.',
            ),
          ),
        );
      } else if (foiAbandonada && novoStatus == 'Concluído') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Leitura concluída!'),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Erro ao atualizar progresso da fanfic: $e');
      debugPrint('$stackTrace');
      if (!mounted) return;
      capsLidosController.text = fanficAtual.capsLidos.toString();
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

    await atualizarProgresso(fanficAtual.capsLidos + 1);
  }


  void alterarProgresso(int quantidade) {
    final atual = int.tryParse(capsLidosController.text) ?? 0;
    final novoProgresso = atual + quantidade;
    atualizarProgresso(novoProgresso);
  }

    @override
    void dispose() {
      linkController.dispose();
      nomeController.dispose();
      autorController.dispose();
      fandomController.dispose();
      categoriaController.dispose();
      linguagemController.dispose();
      sinopseController.dispose();
      totalCapsController.dispose();
      capsLidosController.dispose();
      palavrasController.dispose();
      super.dispose();
    }

  void alterarStatus(String? novoStatus) {
    if (novoStatus == null) return;
    setState(() {
      statusSelecionado = novoStatus;
      final total = int.tryParse(totalCapsController.text);
      if (novoStatus == 'Não iniciado') {
        capsLidosController.text = '0';
      } else if (novoStatus == 'Em andamento') {
        final atual = int.tryParse(capsLidosController.text) ?? 0;
        if (atual == 0) {
          capsLidosController.text = '1';
        }
      } else if (novoStatus == 'Concluído') {
        if (total != null) {
          capsLidosController.text = total.toString();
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

  Future<void> selecionarDataPublicacao() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataPublicacaoSelecionada ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Data de publicação',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );
    if (data != null) {
      setState(() {
        dataPublicacaoSelecionada = data;
      });
    }
  }

  String formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  String formatarDataPublicacao(String data) {
    final dataConvertida = interpretarDataPublicacao(data);
    if (dataConvertida == null) return data;
    return formatarData(dataConvertida);
  }

  void cancelarEdicao() {
    setState(() {
      fanficAtual = widget.fanfic;
      modoEdicao = false;
      inicializarCampos();
    });
  }

  Future<void> salvarEdicao() async {
    final nome = nomeController.text.trim();
    final totalTexto = totalCapsController.text.trim();
    final total = totalTexto.isEmpty ? null : int.tryParse(totalTexto);
    final capitulos = int.tryParse(capsLidosController.text.trim());
    final palavras = int.tryParse(palavrasController.text.trim());
    final agora = DateTime.now();
    final semVisualizacao = agora.difference(ultimaVisualizacao).inDays;
    String novoStatus = statusSelecionado;
    if (novoStatus != 'Concluído' && semVisualizacao >= 7) {
      novoStatus = 'Abandonado';
    }
    if (nome.isEmpty || capitulos == null || palavras == null || palavras < 0 || (totalTexto.isNotEmpty && (total == null || total <= 0))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Confira o título e os valores numéricos.'),
        ),
      );
      return;
    }
    if (capitulos < 0 || (total != null && capitulos > total)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O número de capítulos lidos é inválido.'),
        ),
      );
      return;
    }
    if (statusSelecionado == 'Concluído' && total == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o total de capítulos para concluir a fanfic.'),
        ),
      );
      return;
    }
    if (statusSelecionado == 'Concluído' && total != null && capitulos != total) {
      capsLidosController.text = total.toString();
    }

    final fanficAtualizada = Fanfic(
      id: fanficAtual.id,
      link: linkController.text.trim().isEmpty
          ? null
          : linkController.text.trim(),
      nome: nome,
      autor: autorController.text
          .split(',')
          .map((autor) => autor.trim())
          .where((autor) => autor.isNotEmpty)
          .toList(),
      fandom: fandomController.text
          .split(',')
          .map((fandom) => fandom.trim())
          .where((fandom) => fandom.isNotEmpty)
          .toList(),
      classificacao: classificacaoSelecionada,
      categoria: categoriaController.text
          .split(',')
          .map((categoria) => categoria.trim())
          .where((categoria) => categoria.isNotEmpty)
          .toList(),
      linguagem: linguagemController.text.trim(),
      sinopse: sinopseController.text.trim(),
      totalCaps: total,
      capsLidos: int.parse(capsLidosController.text),
      statusLeitura: novoStatus,
      dataPublicacao: dataPublicacaoSelecionada == null
          ? '' : '${dataPublicacaoSelecionada!.year}-''${dataPublicacaoSelecionada!.month.toString().padLeft(2, '0')}-' '${dataPublicacaoSelecionada!.day.toString().padLeft(2, '0')}',
      numPalavras: palavras,
      ultVerificacao: ultimaVisualizacao.millisecondsSinceEpoch,
      icone: iconeSelecionado,
    );

    setState(() => salvando = true);
    try {
      await widget.onSalvar(fanficAtualizada);
      if (!mounted) return;
      setState(() {
        fanficAtual = fanficAtualizada;
        modoEdicao = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fanfic atualizada com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar a fanfic.')),
      );
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  Future<void> confirmarExclusao() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir fanfic'),
        content: Text('Deseja realmente excluir "${fanficAtual.nome}"?'),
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
      await widget.onExcluir(fanficAtual);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível excluir a fanfic.')),
      );
    }
  }

  Widget controleProgressoFanfics() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Capítulos lidos',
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
                  onPressed: salvando || fanficAtual.capsLidos <= 0
                      ? null
                      : () => alterarProgresso(-1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                SizedBox(
                  width: 75,
                  child: TextField(
                    controller: capsLidosController,
                    enabled: !salvando,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (valor) {
                      final capitulos = int.tryParse(valor);
                      if (capitulos != null) {
                        atualizarProgresso(capitulos);
                      } else {
                        capsLidosController.text = fanficAtual.capsLidos.toString();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '/ ${fanficAtual.totalCaps ?? "?"}',
                  style: const TextStyle(fontSize: 16),
                ),
                IconButton(
                  onPressed: salvando ||
                          (fanficAtual.totalCaps != null && fanficAtual.capsLidos >= fanficAtual.totalCaps!)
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
        title: const Text('Detalhes da fanfic'),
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
            if (modoEdicao) ...[
              campo('Link da fanfic', linkController),
              campo('Título', nomeController),
              campo('Autor(es), separados por vírgula', autorController),
              campo('Fandom(s), separados por vírgula', fandomController),              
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
              campo('Categoria', categoriaController),
              campo('Idioma', linguagemController),
              campo('Sinopse', sinopseController, linhas: 4),
              campo(
                'Total de capítulos',
                totalCapsController,
                tipo: TextInputType.number,
              ),
              campo(
                'Capítulos lidos',
                capsLidosController,
                tipo: TextInputType.number,
              ),
              campo(
                'Número de palavras',
                palavrasController,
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
                onPressed: selecionarDataPublicacao,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  dataPublicacaoSelecionada == null
                      ? 'Selecionar data de publicação'
                      : 'Publicação: ${formatarData(dataPublicacaoSelecionada!)}',
                ),
              ),
              if (dataPublicacaoSelecionada != null)
                TextButton(
                  onPressed: () {
                    setState(() => dataPublicacaoSelecionada = null);
                  },
                  child: const Text('Remover data de publicação'),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: selecionarUltimaVisualizacao,
                icon: const Icon(Icons.history),
                label: Text(
                  'Última visualização: ${formatarData(ultimaVisualizacao)}',
                ),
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
                  label: const Text('Excluir fanfic'),
                ),
              ),
            ] else ...[
              Center(
                child: Text(
                  fanficAtual.nome,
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
                      informacao('Autor(es)', fanficAtual.autor.join(', ')),
                      informacao('Fandom(s)', fanficAtual.fandom.join(', ')),
                      informacao('Classificação', fanficAtual.classificacao ?? '',),
                      informacao('Categoria', fanficAtual.categoria.join(', ')),
                      informacao('Idioma', fanficAtual.linguagem),
                      informacao('Sinopse', fanficAtual.sinopse),
                      controleProgressoFanfics(),
                      informacao(
                        'Número de palavras',
                        fanficAtual.numPalavras.toString(),
                      ),
                      informacao(
                        'Data de publicação',
                        fanficAtual.dataPublicacao.isEmpty
                            ? ''
                            : formatarDataPublicacao(
                                fanficAtual.dataPublicacao,
                              ),
                      ),
                      informacao('Status de leitura', fanficAtual.statusLeitura),
                      informacao(
                        'Última visualização',
                        formatarData(DateTime.fromMillisecondsSinceEpoch(
                          fanficAtual.ultVerificacao,
                        )),
                      ),
                      if (fanficAtual.link != null &&
                        fanficAtual.link!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Link da fanfic',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: abrirLinkFanfic,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.open_in_new,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                fanficAtual.link!,
                                style: const TextStyle(
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (fanficAtual.statusLeitura == 'Abandonado')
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
                  label: const Text('Excluir fanfic'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
