import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

void main() {
  test('consulta o ViaCEP com um CEP normalizado', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://viacep.com.br/ws/01001000/json/');
      return http.Response(
        '{"cep":"01001-000","logradouro":"Praça da Sé","complemento":"","bairro":"Sé","localidade":"São Paulo","uf":"SP"}',
        200,
      );
    });
    final repository = ViaCepHttpRepository(client);

    final endereco = await repository.buscarPorCep('01001-000');

    expect(endereco.uf, 'SP');
  });

  test('falha para CEP inexistente', () async {
    final repository = ViaCepHttpRepository(
      MockClient((_) async => http.Response('{"erro":true}', 200)),
    );

    expect(repository.buscarPorCep('01001000'), throwsA(isA<CepNaoEncontradoException>()));
  });

  test('falha para status inesperado', () async {
    final repository = ViaCepHttpRepository(
      MockClient((_) async => http.Response('', 500)),
    );

    expect(repository.buscarPorCep('01001000'), throwsA(isA<ViaCepHttpException>()));
  });

  test('falha para JSON inválido', () async {
    final repository = ViaCepHttpRepository(
      MockClient((_) async => http.Response('{', 200)),
    );

    expect(
      repository.buscarPorCep('01001000'),
      throwsA(isA<ViaCepRespostaInvalidaException>()),
    );
  });
}
