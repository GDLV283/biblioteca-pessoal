class Livro {
  final int id;
  final String nome;
  final List<String> autor;
  final String sinopse;
  final String? thumb;
  final List<String> categoria;
  final String linguagem;
  final int? totalPaginas;
  final int paginasLidas;
  final String statusLeitura;
  final int ultVerificacao;

  const Livro({
    required this.id,
    required this.nome,
    required this.autor,
    required this.sinopse,
    required this.thumb,
    required this.categoria,
    required this.linguagem,
    required this.totalPaginas,
    required this.paginasLidas,
    required this.statusLeitura,
    required this.ultVerificacao,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'autor': autor,
      'sinopse': sinopse,
      'thumb': thumb,
      'categoria': categoria,
      'linguagem': linguagem,
      'totalPaginas': totalPaginas,
      'paginasLidas': paginasLidas,
      'statusLeitura': statusLeitura,
      'ultVerificacao': ultVerificacao,
    };
  }

  factory Livro.fromMap(Map<String, dynamic> mapa) {
    return Livro(
      id: mapa['id'] as int,
      nome: mapa['nome'] as String? ?? '',
      autor: List<String>.from(mapa['autor'] ?? []),
      sinopse: mapa['sinopse'] as String? ?? '',
      thumb: mapa['thumb'] as String?,
      categoria: List<String>.from(mapa['categoria'] ?? []),
      linguagem: mapa['linguagem'] as String? ?? '',
      totalPaginas: mapa['totalPaginas'] as int?,
      paginasLidas: mapa['paginasLidas'] as int? ?? 0,
      statusLeitura: mapa['statusLeitura'] as String? ?? 'Não iniciado',
      ultVerificacao: mapa['ultVerificacao'] as int? ?? 0,
    );
  }
}
