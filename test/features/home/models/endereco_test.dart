import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';

void main() {
  test('serializa e desserializa todas as strings, inclusive vazias', () {
    const endereco = Endereco(
      cep: '12345678',
      logradouro: '',
      numero: '',
      complemento: '',
      bairro: '',
      cidade: '',
      uf: '',
    );

    expect(Endereco.fromJson(endereco.toJson()).toJson(), endereco.toJson());
    expect(endereco.cepFormatado, '12345-678');
  });
}
