import 'package:material_ui/material_ui.dart';
import '../models/fanfic.dart';
import '../models/livro.dart';
import 'package:biblioteca_pessoal/widgets/item_fanfic.dart';
import 'package:biblioteca_pessoal/widgets/item_livro.dart';

class TelaLeituras extends StatefulWidget {
  final List<Livro> listaLivros;
  final List<Fanfic> listaFanfics;
  final Future<void> Function(Livro livro) onLivroExcluir;
  final Future<void> Function(Fanfic fanfic) onFanficExcluir;
  final Future<void> Function(Livro livro) onAbrirLivro;
  final Future<void> Function(Fanfic fanfic) onAbrirFanfic;

  const TelaLeituras({
    super.key,
    required this.listaLivros,
    required this.listaFanfics,
    required this.onLivroExcluir,
    required this.onFanficExcluir,
    required this.onAbrirLivro,
    required this.onAbrirFanfic,
  });

  @override
  State<TelaLeituras> createState() => _TelaLeiturasState();
}

class _TelaLeiturasState extends State<TelaLeituras> {
  String tipoSelecionado = 'Tudo';
  String campoPesquisa = 'Título';
  String textoPesquisa = '';
  bool modoSelecao = false;
  final Set<String> selecionados = {};
  String chaveLivro(Livro livro) => 'livro_${livro.id}';
  String chaveFanfic(Fanfic fanfic) => 'fanfic_${fanfic.id}';

  List<Livro> get livrosFiltrados {
    if (tipoSelecionado == 'Fanfics') return [];
    return widget.listaLivros.where((livro) {
      final pesquisa = textoPesquisa.toLowerCase().trim();
      if (pesquisa.isEmpty) return true;
      switch (campoPesquisa) {
        case 'Autor':
          return livro.autor.any(
            (autor) => autor.toLowerCase().contains(pesquisa),
          );
        case 'Categoria':
          return livro.categoria.any(
            (categoria) => categoria.toLowerCase().contains(pesquisa),
          );
        default:
          return livro.nome.toLowerCase().contains(pesquisa);
      }
    }).toList();
  }

  List<Fanfic> get fanficsFiltradas {
    if (tipoSelecionado == 'Livros') return [];
    return widget.listaFanfics.where((fanfic) {
      final pesquisa = textoPesquisa.toLowerCase().trim();
      if (pesquisa.isEmpty) return true;
      switch (campoPesquisa) {
        case 'Autor':
          return fanfic.autor.any(
            (autor) => autor.toLowerCase().contains(pesquisa),
          );
        case 'Categoria':
          return fanfic.categoria.any(
            (categoria) => categoria.toLowerCase().contains(pesquisa),
          );
        default:
          return fanfic.nome.toLowerCase().contains(pesquisa);
      }
    }).toList();
  }

  List<String> get sugestoes {
    final valores = <String>[];
    final livros = tipoSelecionado == 'Fanfics' ? <Livro>[] : widget.listaLivros;
    final fanfics = tipoSelecionado == 'Livros' ? <Fanfic>[] : widget.listaFanfics;
    for (final livro in livros) {
      if (campoPesquisa == 'Título') {
        valores.add(livro.nome);
      } else if (campoPesquisa == 'Autor') {
        valores.addAll(livro.autor);
      } else {
        valores.addAll(livro.categoria);
      }
    }

    for (final fanfic in fanfics) {
      if (campoPesquisa == 'Título') {
        valores.add(fanfic.nome);
      } else if (campoPesquisa == 'Autor') {
        valores.addAll(fanfic.autor);
      } else {
        valores.addAll(fanfic.categoria);
      }
    }
    return valores.toSet().where((valor) {
      return valor.toLowerCase().contains(textoPesquisa.toLowerCase());
    }).toList();
  }

  void alternarSelecao(String chave) {
    setState(() {
      if (selecionados.contains(chave)) {
        selecionados.remove(chave);
      } else {
        selecionados.add(chave);
      }
    });
  }

  void alternarModoSelecao() {
    setState(() {
      modoSelecao = !modoSelecao;
      selecionados.clear();
    });
  }

  Future<void> excluirSelecionados() async {
    if (selecionados.isEmpty) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir leituras?'),
        content: Text(
          'Deseja excluir ${selecionados.length} item(ns) selecionado(s)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    final livrosParaExcluir = widget.listaLivros.where((livro) => selecionados.contains(chaveLivro(livro))).toList();
    final fanficsParaExcluir = widget.listaFanfics.where((fanfic) => selecionados.contains(chaveFanfic(fanfic))).toList();
    for (final livro in livrosParaExcluir) {
      await widget.onLivroExcluir(livro);
    }
    for (final fanfic in fanficsParaExcluir) {
      await widget.onFanficExcluir(fanfic);
    }
    if (!mounted) return;
    setState(() {
      selecionados.clear();
      modoSelecao = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Leituras excluídas com sucesso.')),
    );
  }

  Widget construirCardLivro(Livro livro) {
    final chave = chaveLivro(livro);
    return Stack(
      children: [
        ItemLivro(
          livro: livro,
          onTap: () {
            if (modoSelecao) {
              alternarSelecao(chave);
            } else {
              widget.onAbrirLivro(livro);
            }
          },
        ),
        if (modoSelecao)
          Positioned(
            top: 4,
            right: 4,
            child: Checkbox(
              value: selecionados.contains(chave),
              onChanged: (_) => alternarSelecao(chave),
            ),
          ),
      ],
    );
  }

  Widget construirCardFanfic(Fanfic fanfic) {
    final chave = chaveFanfic(fanfic);
    return Stack(
      children: [
        ItemFanfic(
          fanfic: fanfic,
          onTap: () {
            if (modoSelecao) {
              alternarSelecao(chave);
            } else {
              widget.onAbrirFanfic(fanfic);
            }
          },
        ),
        if (modoSelecao)
          Positioned(
            top: 4,
            right: 4,
            child: Checkbox(
              value: selecionados.contains(chave),
              onChanged: (_) => alternarSelecao(chave),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final livros = livrosFiltrados;
    final fanfics = fanficsFiltradas;
    final opcoes = sugestoes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas leituras'),
        actions: [
          IconButton(
            tooltip: modoSelecao ? 'Cancelar seleção' : 'Selecionar leituras',
            onPressed: alternarModoSelecao,
            icon: Icon(
              modoSelecao ? Icons.close : Icons.checklist,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                for (final tipo in ['Tudo', 'Livros', 'Fanfics'])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            tipoSelecionado = tipo;
                            selecionados.clear();
                          });
                        },
                        child: Text(tipo),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  value: campoPesquisa,
                  decoration: const InputDecoration(
                    labelText: 'Pesquisar por',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  items: ['Título', 'Autor', 'Categoria']
                      .map(
                        (campo) => DropdownMenuItem(
                          value: campo,
                          child: Text(campo),
                        ),
                      )
                      .toList(),
                  onChanged: (valor) {
                    if (valor == null) return;

                    setState(() {
                      campoPesquisa = valor;
                      textoPesquisa = '';
                    });
                  },
                ),
                const SizedBox(height: 12),
                Autocomplete<String>(
                  key: ValueKey(campoPesquisa),
                  optionsBuilder: (valor) {
                    final consulta = valor.text.toLowerCase().trim();

                    if (consulta.isEmpty) {
                      return const Iterable<String>.empty();
                    }

                    return opcoes.where(
                      (opcao) => opcao.toLowerCase().contains(consulta),
                    );
                  },
                  onSelected: (valor) {
                    setState(() {
                      textoPesquisa = valor;
                    });
                  },
                  fieldViewBuilder: (
                    context,
                    controller,
                    focusNode,
                    onFieldSubmitted,
                  ) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        labelText: 'Buscar leitura',
                        hintText: 'Digite para pesquisar...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            controller.clear();
                            setState(() {
                              textoPesquisa = '';
                            });
                          },
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (valor) {
                        setState(() {
                          textoPesquisa = valor;
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          if (modoSelecao)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${selecionados.length} selecionado(s)'),
                  TextButton.icon(
                    onPressed: selecionados.isEmpty
                        ? null
                        : excluirSelecionados,
                    icon: const Icon(Icons.delete),
                    label: const Text('Excluir selecionados'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
            child: livros.isEmpty && fanfics.isEmpty
                ? const Center(
                    child: Text('Nenhuma leitura encontrada.'),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final largura = constraints.maxWidth;
                      int colunas;
                      if (largura >= 1200) {
                        colunas = 5;
                      } else if (largura >= 950) {
                        colunas = 4;
                      } else if (largura >= 650) {
                        colunas = 3;
                      } else if (largura >= 400) {
                        colunas = 2;
                      } else {
                        colunas = 1;
                      }
                      final totalItens = livros.length + fanfics.length;
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: colunas,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 330,
                        ),
                        itemCount: totalItens,
                        itemBuilder: (context, indice) {
                          if (indice < livros.length) {
                            return construirCardLivro(livros[indice]);
                          }
                          final indiceFanfic = indice - livros.length;
                          return construirCardFanfic(fanfics[indiceFanfic]);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}