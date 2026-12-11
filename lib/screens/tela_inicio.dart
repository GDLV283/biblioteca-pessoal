import 'package:biblioteca_pessoal/widgets/item_fanfic.dart';
import 'package:biblioteca_pessoal/widgets/item_livro.dart';
import 'package:material_ui/material_ui.dart';
import '../models/fanfic.dart';
import '../models/livro.dart';
import '../services/livro_service.dart';
import '../services/fanfic_service.dart';
import 'tela_leituras.dart';
import 'tela_cadastro.dart';
import 'tela_estatisticas.dart';
import 'tela_detalhes_livros.dart';
import 'tela_detalhes_fanfics.dart';
import '../services/notificacao_service.dart';


class TelaInicio extends StatefulWidget {
  const TelaInicio({super.key});
  @override
  State<TelaInicio> createState() => _TelaInicioState();
}

class _TelaInicioState extends State<TelaInicio> {
  int indiceTelaAtual = 0;
  final LivroService livroService = LivroService();
  final FanficService fanficService = FanficService();
  List<Livro> listaLivros = [];
  List<Fanfic> listaFanfics = [];
  bool carregando = true;
  String? erro;  
  bool mostrarTodosLendo = false;
  bool mostrarTodosAbandonados = false;
  bool estadoAbandonado(String status) {
  return status.trim().toLowerCase() == 'abandonado';
  }
  bool visualizadoRecentemente(int ultVerificacao) {
    final ultimaVerificacao = DateTime.fromMillisecondsSinceEpoch(
      ultVerificacao,
    );
    return DateTime.now().difference(ultimaVerificacao) <
        const Duration(days: 7);
  }
  int calcularColunas(double largura) {
    if (largura >= 1200) {
      return 4;
    } else if (largura >= 900) {
      return 3;
    } else if (largura >= 600) {
      return 2;
    } else {
      return 1;
    }
  }
  
  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  

  Future<void> updatedAbandonadosAuto(List<Livro> livros, List<Fanfic> fanfics,) 
  async {
    final agora = DateTime.now();
    for (int i = 0; i < livros.length; i++) {
      final livro = livros[i];
      final ultimaVerificacao = DateTime.fromMillisecondsSinceEpoch(livro.ultVerificacao);
      final diasSemVerificacao = agora.difference(ultimaVerificacao).inDays;
      final emAndamento = livro.statusLeitura.trim().toLowerCase() == 'em andamento';
      if (!emAndamento) continue;
      if (diasSemVerificacao >= 6 && diasSemVerificacao < 7) {
        await NotificacaoService.lembreteLeitura(livro.nome);
      }
      if (diasSemVerificacao >= 7) {
        final livroAtualizado = Livro(
          id: livro.id,
          nome: livro.nome,
          autor: livro.autor,
          sinopse: livro.sinopse,
          thumb: livro.thumb,
          categoria: livro.categoria,
          linguagem: livro.linguagem,
          totalPaginas: livro.totalPaginas,
          paginasLidas: livro.paginasLidas,
          statusLeitura: 'Abandonado',
          ultVerificacao: livro.ultVerificacao,
        );

        livros[i] = livroAtualizado;
        await livroService.editarLivro(livroAtualizado);
        await NotificacaoService.leituraAbandonada(livro.nome);
      }
    }
    for (int i = 0; i < fanfics.length; i++) {
      final fanfic = fanfics[i];
      final ultimaVerificacao = DateTime.fromMillisecondsSinceEpoch(fanfic.ultVerificacao);
      final diasSemVerificacao = agora.difference(ultimaVerificacao).inDays;
      final emAndamento = fanfic.statusLeitura.trim().toLowerCase() == 'em andamento';
      if (!emAndamento) continue;
      if (diasSemVerificacao >= 6 && diasSemVerificacao < 7) {
        await NotificacaoService.lembreteLeitura(fanfic.nome);
      }

      if (diasSemVerificacao >= 7) {
        final fanficAtualizada = Fanfic(
          id: fanfic.id,
          link: fanfic.link,
          nome: fanfic.nome,
          autor: fanfic.autor,
          fandom: fanfic.fandom,
          classificacao: fanfic.classificacao,
          categoria: fanfic.categoria,
          linguagem: fanfic.linguagem,
          sinopse: fanfic.sinopse,
          totalCaps: fanfic.totalCaps,
          capsLidos: fanfic.capsLidos,
          statusLeitura: 'Abandonado',
          dataPublicacao: fanfic.dataPublicacao,
          numPalavras: fanfic.numPalavras,
          ultVerificacao: fanfic.ultVerificacao,
          icone: fanfic.icone,
        );

        fanfics[i] = fanficAtualizada;
        await fanficService.editarFanfic(fanficAtualizada);
        await NotificacaoService.leituraAbandonada(fanfic.nome);
      }
    }
  }

  Future<void> carregarDados() async {
    setState(() {
      carregando = true;
      erro = null;
    });    
    try {
      final livros = await livroService.buscarLivros();
      final fanfics = await fanficService.buscarFanfics();
      await updatedAbandonadosAuto(livros, fanfics,);
      if (!mounted) return;
        setState(() {
          listaLivros = livros;
          listaFanfics = fanfics;
          carregando = false;
          
        });
    } catch (_) {
      if (!mounted) return; 
      setState(() => erro = 'Não foi possível carregar sua biblioteca.');    
    } finally {
      if (mounted) {
        setState(() => carregando = false);
      }      
    }        
  }

  Future<void> adicionarLivro(Livro livro) async {
    await livroService.salvarLivro(livro);
    if (!mounted) return;
    setState(() {
      listaLivros.add(livro);
    });
  }
  Future<void> adicionarFanfic(Fanfic fanfic) async {
    await fanficService.salvarFanfic(fanfic);
    if (!mounted) return;
    setState(() {
      listaFanfics.add(fanfic);
    });
  }
  Future<void> atualizarLivro(Livro livro) async {
    await livroService.editarLivro(livro);
    if (!mounted) return;
    setState(() {
      final indice = listaLivros.indexWhere(
        (item) => item.id == livro.id,
      );
      if (indice != -1) {
        listaLivros[indice] = livro;
      }
    });
  }
  Future<void> atualizarFanfic(Fanfic fanfic) async {
    await fanficService.editarFanfic(fanfic);
    if (!mounted) return;
    setState(() {
      final indice = listaFanfics.indexWhere(
        (item) => item.id == fanfic.id,
      );
      if (indice != -1) {
        listaFanfics[indice] = fanfic;
      }
    });
  }
  Future<void> excluirLivro(Livro livro) async {
    await livroService.excluirLivro(livro.id);
    if (!mounted) return;
    setState(() {
      listaLivros.removeWhere(
        (item) => item.id == livro.id,
      );
    });
  }
  Future<void> excluirFanfic(Fanfic fanfic) async {
    await fanficService.excluirFanfic(fanfic.id);
    if (!mounted) return;
    setState(() {
      listaFanfics.removeWhere(
        (item) => item.id == fanfic.id,
      );
    });
  }

Future<void> abrirDetalhesLivro(Livro livro) async {
  final livroAtualizado = Livro(
    id: livro.id,
    nome: livro.nome,
    autor: livro.autor,
    sinopse: livro.sinopse,
    thumb: livro.thumb,
    categoria: livro.categoria,
    linguagem: livro.linguagem,
    totalPaginas: livro.totalPaginas,
    paginasLidas: livro.paginasLidas,
    statusLeitura: livro.statusLeitura,
    ultVerificacao: DateTime.now().millisecondsSinceEpoch,
  );

  await atualizarLivro(livroAtualizado);
  if (!mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => TelaDetalhesLivros(
        livro: livroAtualizado,
        onSalvar: atualizarLivro,
        onExcluir: excluirLivro,
      ),
    ),
  );
}

Future<void> abrirDetalhesFanfic(Fanfic fanfic) async {
  final fanficAtualizada = Fanfic(
    id: fanfic.id,
    link: fanfic.link,
    nome: fanfic.nome,
    autor: fanfic.autor,
    fandom: fanfic.fandom,
    classificacao: fanfic.classificacao,
    categoria: fanfic.categoria,
    linguagem: fanfic.linguagem,
    sinopse: fanfic.sinopse,
    totalCaps: fanfic.totalCaps,
    capsLidos: fanfic.capsLidos,
    statusLeitura: fanfic.statusLeitura,
    dataPublicacao: fanfic.dataPublicacao,
    numPalavras: fanfic.numPalavras,
    ultVerificacao: DateTime.now().millisecondsSinceEpoch,
    icone: fanfic.icone,
  );
  await atualizarFanfic(fanficAtualizada);
  if (!mounted) return;
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => TelaDetalhesFanfics(
        fanfic: fanficAtualizada,
        onSalvar: atualizarFanfic,
        onExcluir: excluirFanfic,
      ),
    ),
  );
  }
  
  Widget construirGridMisto(
    List<Livro> livros,
    List<Fanfic> fanfics,
    int colunas, {
    required bool mostrarTodos,
    bool ordenarPorVerificacao = false,
  }) {
    final itens = [
      ...livros.map((livro) => {
        'tipo': 'livro',
        'item': livro,
        'verificacao': livro.ultVerificacao,
        'status': livro.statusLeitura,
      }),
      ...fanfics.map((fanfic) => {
        'tipo': 'fanfic',
        'item': fanfic,
        'verificacao': fanfic.ultVerificacao,
        'status': fanfic.statusLeitura,
      }),
    ];
    if (ordenarPorVerificacao) {
      itens.sort((a, b) {
        return (a['verificacao'] as int).compareTo(b['verificacao'] as int);
      });
    }
    final itensExibidos = mostrarTodos ? itens : itens.take(6).toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itensExibidos.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: colunas,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 330,
      ),
      itemBuilder: (context, indice) {
        final item = itensExibidos[indice];
        final status = item['status'] as String;
        final verificacao = item['verificacao'] as int;
        final visRecentemente = estadoAbandonado(status) && visualizadoRecentemente(verificacao);
        Widget card;
        if (item['tipo'] == 'livro') {
          final livro = item['item'] as Livro;
          card = ItemLivro(
            livro: livro,
            onTap: () => abrirDetalhesLivro(livro),
          );
        } else {
          final fanfic = item['item'] as Fanfic;
          card = ItemFanfic(
            fanfic: fanfic,
            onTap: () => abrirDetalhesFanfic(fanfic),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (visRecentemente)
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Chip(
                  avatar: Icon(Icons.visibility, size: 16),
                  label: Text(
                    'Abandonado (visualizado recentemente)',
                  ),
                ),
              ),
            Expanded(child: card),
          ],
        );
      },
    );
  }

  Widget construirGridLivros(
    List<Livro> livros,
    int colunas,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: livros.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: colunas,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 310,
      ),
      itemBuilder: (context, indice) {
        final livro = livros[indice];

        final visRecentemente =
            estadoAbandonado(livro.statusLeitura) &&
            visualizadoRecentemente(livro.ultVerificacao);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (visRecentemente)
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Chip(
                  avatar: Icon(Icons.visibility, size: 16),
                  label: Text('Abandonado (visualizado recentemente)'),
                ),
              ),
            Expanded(
              child: ItemLivro(
                livro: livro,
                onTap: () => abrirDetalhesLivro(livro),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget construirGridFanfics(
    List<Fanfic> fanfics,
    int colunas,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: fanfics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: colunas,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 330,
      ),
      itemBuilder: (context, indice) {
        final fanfic = fanfics[indice];

        final visRecentemente =
            estadoAbandonado(fanfic.statusLeitura) &&
            visualizadoRecentemente(fanfic.ultVerificacao);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (visRecentemente)
              const Padding(
                padding: EdgeInsets.only(bottom: 6, left: 4),
                child: Chip(
                  avatar: Icon(Icons.visibility, size: 16),
                  label: Text('Abandonado (visualizado recentemente)'),
                ),
              ),
            Expanded(
              child: ItemFanfic(
                fanfic: fanfic,
                onTap: () => abrirDetalhesFanfic(fanfic),
              ),
            ),
          ],
        );
      },
    );
    }
  @override
  Widget build(BuildContext context) {
    if (carregando) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    final telas = [
      construirInicio(),
      TelaLeituras(
        listaLivros: listaLivros,
        listaFanfics: listaFanfics,
        onFanficExcluir: excluirFanfic,
        onLivroExcluir: excluirLivro,
        onAbrirFanfic: abrirDetalhesFanfic,
        onAbrirLivro: abrirDetalhesLivro,
      ),
      TelaCadastro(
        onLivroSalvo: adicionarLivro,
        onFanficSalva: adicionarFanfic,
      ),
      TelaEstatisticas(
        listaLivros: listaLivros,
        listaFanfics: listaFanfics,
      ),
    ];
    return Scaffold(
      body: IndexedStack(
        index: indiceTelaAtual,
        children: telas,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: indiceTelaAtual,
        onDestinationSelected: (indice) {
          setState(() {
            indiceTelaAtual = indice;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: 'Leituras',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Cadastrar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Estatísticas',
          ),
        ],
      ),
    );
  }
  
Widget construirInicio() {
  final largura = MediaQuery.of(context).size.width;
  final colunas = calcularColunas(largura);
  final livrosLendo = listaLivros.where((livro) => livro.statusLeitura == 'Em andamento').toList();
  final fanficsLendo = listaFanfics.where((fanfic) => fanfic.statusLeitura == 'Em andamento').toList();
  final livrosAbandonados = listaLivros.where((livro) => estadoAbandonado(livro.statusLeitura)).toList();
  final fanficsAbandonadas = listaFanfics.where((fanfic) => estadoAbandonado(fanfic.statusLeitura)).toList();

  if (erro != null) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(erro!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: carregarDados,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
    return Scaffold(
    appBar: AppBar(
      title: const Text('Minha Estante Particular'),
      actions: [
        IconButton(
          tooltip: 'Ativar notificações',
          icon: const Icon(Icons.notifications_active_outlined),
          onPressed: () async {
            final permitido =
                await NotificacaoService.solicitarPermissao();
            if (!mounted) return;
            if (permitido) {
              await carregarDados();
            }
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  permitido ? 'Notificações ativadas' : 'Permissão de notificações não concedida.',
                ),
              ),
            );
          },
        ),
      ],
    ),
    body: Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lendo atualmente',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (livrosLendo.isEmpty && fanficsLendo.isEmpty)
                const Center(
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
                            'Nenhuma leitura em andamento',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Suas leituras em andamento aparecerão aqui.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else ...[
                construirGridMisto(livrosLendo, fanficsLendo, colunas, mostrarTodos: mostrarTodosLendo,
                ),
                if (livrosLendo.length + fanficsLendo.length > 6)
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          mostrarTodosLendo = !mostrarTodosLendo;
                        });
                      },
                      icon: Icon(
                        mostrarTodosLendo
                            ? Icons.expand_less
                            : Icons.expand_more,
                      ),
                      label: Text(
                        mostrarTodosLendo
                            ? 'Mostrar menos'
                            : 'Mostrar todas',
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 24),
              const Text(
                'Esqueceu? Leia mais tarde',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (livrosAbandonados.isEmpty && fanficsAbandonadas.isEmpty)
                const Center(
                  child: Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmark_border,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Sua lista está vazia',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Sua leitura está em dia!',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else ...[
                construirGridMisto(livrosAbandonados, fanficsAbandonadas, colunas, mostrarTodos: mostrarTodosAbandonados, ordenarPorVerificacao: true,
                ),
                if (livrosAbandonados.length + fanficsAbandonadas.length > 6)
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          mostrarTodosAbandonados = !mostrarTodosAbandonados;
                        });
                      },
                      icon: Icon(
                        mostrarTodosAbandonados
                            ? Icons.expand_less
                            : Icons.expand_more,
                      ),
                      label: Text(
                        mostrarTodosAbandonados
                            ? 'Mostrar menos'
                            : 'Mostrar todas',
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        if (mostrarTodosLendo || mostrarTodosAbandonados)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              onPressed: () {
                setState(() {
                  mostrarTodosLendo = false;
                  mostrarTodosAbandonados = false;
                });
              },
              icon: const Icon(Icons.unfold_less),
              label: const Text('Recolher listas'),
            ),
          ),
      ],
    ),
  );
}
}
