class Endereco {
  const Endereco({
    required this.cep,
    required this.logradouro,
    required this.numero,
    required this.complemento,
    required this.bairro,
    required this.cidade,
    required this.uf,
  });

  final String cep;
  final String logradouro;
  final String numero;
  final String complemento;
  final String bairro;
  final String cidade;
  final String uf;

  factory Endereco.fromJson(Map<String, dynamic> json) {
    return Endereco(
      cep: _string(json['cep']),
      logradouro: _string(json['logradouro']),
      numero: _string(json['numero']),
      complemento: _string(json['complemento']),
      bairro: _string(json['bairro']),
      cidade: _string(json['cidade']),
      uf: _string(json['uf']),
    );
  }

  Map<String, String> toJson() {
    return {
      'cep': cep,
      'logradouro': logradouro,
      'numero': numero,
      'complemento': complemento,
      'bairro': bairro,
      'cidade': cidade,
      'uf': uf,
    };
  }

  String get cepFormatado {
    final digitos = cep.replaceAll(RegExp(r'\D'), '');
    if (digitos.length != 8) {
      return cep;
    }
    return '${digitos.substring(0, 5)}-${digitos.substring(5)}';
  }

  String get logradouroENumero {
    if (logradouro.isEmpty) {
      return numero;
    }
    if (numero.isEmpty) {
      return logradouro;
    }
    return '$logradouro, $numero';
  }

  String get cidadeEUf {
    if (cidade.isEmpty) {
      return uf;
    }
    if (uf.isEmpty) {
      return cidade;
    }
    return '$cidade/$uf';
  }

  static String _string(Object? value) => value is String ? value : '';
}
