class Fanfic {
  final int id;
  final String? link;
  final String nome;
  final List<String> autor;
  final List<String> fandom;
  final String? classificacao;
  final List<String> categoria;
  final String linguagem;
  final String sinopse;
  final int? totalCaps;
  final int capsLidos;
  final String statusLeitura;
  final String dataPublicacao;
  final int numPalavras;
  final int ultVerificacao;
  final String icone;

  const Fanfic({
    required this.id,
    required this.link,
    required this.nome,
    required this.autor,
    required this.fandom,
    required this.classificacao,
    required this.categoria,
    required this.linguagem,
    required this.sinopse,
    required this.totalCaps,
    required this.capsLidos,
    required this.statusLeitura,
    required this.dataPublicacao,
    required this.numPalavras,
    required this.ultVerificacao,
    this.icone = 'auto-stories',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'link': link,
      'nome': nome,
      'autor': autor,
      'fandom': fandom,
      'classificacao': classificacao,
      'categoria': categoria,
      'linguagem': linguagem,
      'sinopse': sinopse,
      'totalCaps': totalCaps,
      'capsLidos': capsLidos,
      'statusLeitura': statusLeitura,
      'dataPublicacao': dataPublicacao,
      'numPalavras': numPalavras,
      'ultVerificacao': ultVerificacao,
      'icone': icone,
    };
  }

  factory Fanfic.fromMap(Map<String, dynamic> mapa) {
    return Fanfic(
      id: mapa['id'] as int,
      link: mapa['link'] as String?,
      nome: mapa['nome'] as String? ?? '',
      autor: List<String>.from(mapa['autor'] ?? []),
      fandom: List<String>.from(mapa['fandom'] ?? []),
      classificacao: mapa['classificacao'] as String?,
      categoria: List<String>.from(mapa['categoria'] ?? []),
      linguagem: mapa['linguagem'] as String? ?? '',
      sinopse: mapa['sinopse'] as String? ?? '',
      totalCaps: mapa['totalCaps'] as int?,
      capsLidos: mapa['capsLidos'] as int? ?? 0,
      statusLeitura: mapa['statusLeitura'] as String? ?? 'Não iniciado',
      dataPublicacao: mapa['dataPublicacao'] as String? ?? '',
      numPalavras: mapa['numPalavras'] as int? ?? 0,
      ultVerificacao: mapa['ultVerificacao'] as int? ?? 0,
      icone: mapa['icone'] as String? ?? 'auto-stories',
    );
  }
}
