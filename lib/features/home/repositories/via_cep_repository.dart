import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';

abstract class ViaCepRepository {
  Future<EnderecoViaCep> buscarPorCep(String cep);
}

class ViaCepHttpRepository implements ViaCepRepository {
  ViaCepHttpRepository(this._client);

  final http.Client _client;

  @override
  Future<EnderecoViaCep> buscarPorCep(String cep) async {
    final cepNormalizado = normalizarCep(cep);
    if (cepNormalizado.length != 8) {
      throw CepInvalidoException(cep);
    }

    try {
      final response = await _client.get(
        Uri.parse('https://viacep.com.br/ws/$cepNormalizado/json/'),
      );
      if (response.statusCode != 200) {
        throw ViaCepHttpException(response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ViaCepRespostaInvalidaException();
      }
      if (decoded['erro'] == true) {
        throw const CepNaoEncontradoException();
      }
      return EnderecoViaCep.fromJson(decoded);
    } on ViaCepException {
      rethrow;
    } on FormatException {
      throw const ViaCepRespostaInvalidaException();
    } on Exception catch (error) {
      throw ViaCepFalhaDeRedeException(error);
    }
  }
}

String normalizarCep(String valor) => valor.replaceAll(RegExp(r'\D'), '');

sealed class ViaCepException implements Exception {
  const ViaCepException();
}

class CepInvalidoException extends ViaCepException {
  const CepInvalidoException(this.cep);

  final String cep;
}

class CepNaoEncontradoException extends ViaCepException {
  const CepNaoEncontradoException();
}

class ViaCepHttpException extends ViaCepException {
  const ViaCepHttpException(this.statusCode);

  final int statusCode;
}

class ViaCepRespostaInvalidaException extends ViaCepException {
  const ViaCepRespostaInvalidaException();
}

class ViaCepFalhaDeRedeException extends ViaCepException {
  const ViaCepFalhaDeRedeException(this.causa);

  final Object causa;
}
