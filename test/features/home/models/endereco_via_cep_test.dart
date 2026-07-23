import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';

void main() {
  test('mapeia a resposta completa do ViaCEP', () {
    final endereco = EnderecoViaCep.fromJson({
      'cep': '01001-000',
      'logradouro': 'Praça da Sé',
      'complemento': 'lado ímpar',
      'bairro': 'Sé',
      'localidade': 'São Paulo',
      'uf': 'SP',
    });

    expect(endereco.cidade, 'São Paulo');
    expect(endereco.logradouro, 'Praça da Sé');
  });

  test('preserva campos vazios retornados pelo ViaCEP', () {
    final endereco = EnderecoViaCep.fromJson({
      'cep': '',
      'logradouro': '',
      'complemento': '',
      'bairro': '',
      'localidade': '',
      'uf': '',
    });

    expect(endereco.complemento, isEmpty);
    expect(endereco.bairro, isEmpty);
    expect(endereco.cidade, isEmpty);
  });
}
