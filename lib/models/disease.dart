// lib/models/disease.dart
class Disease {
  final String fatorDeRisco;
  final String cidComPonto;
  final String cidSemPonto;
  final String nomeCondicao;
  final String categoria;

  Disease({
    required this.fatorDeRisco,
    required this.cidComPonto,
    required this.cidSemPonto,
    required this.nomeCondicao,
    required this.categoria,
  });

  factory Disease.fromJson(Map<String, dynamic> json) {
    return Disease(
      fatorDeRisco: json['fator_de_risco'],
      cidComPonto: json['cid_com_ponto'],
      cidSemPonto: json['cid_sem_ponto'],
      nomeCondicao: json['nome_condicao'],
      categoria: json['categoria'],
    );
  }
}