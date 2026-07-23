class EnderecoViaCep {
  const EnderecoViaCep({
    required this.cep,
    required this.logradouro,
    required this.complemento,
    required this.bairro,
    required this.cidade,
    required this.uf,
  });

  final String cep;
  final String logradouro;
  final String complemento;
  final String bairro;
  final String cidade;
  final String uf;

  factory EnderecoViaCep.fromJson(Map<String, dynamic> json) {
    return EnderecoViaCep(
      cep: _string(json['cep']),
      logradouro: _string(json['logradouro']),
      complemento: _string(json['complemento']),
      bairro: _string(json['bairro']),
      cidade: _string(json['localidade']),
      uf: _string(json['uf']),
    );
  }

  static String _string(Object? value) => value is String ? value : '';
}
