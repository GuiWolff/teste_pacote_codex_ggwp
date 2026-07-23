import 'package:flutter/foundation.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

class EnderecoFormViewModel extends ChangeNotifier {
  EnderecoFormViewModel(this._repository);

  final ViaCepRepository _repository;

  String _cepNormalizado = '';
  bool _consultando = false;
  String? _erro;
  bool _descartada = false;
  int _geracaoConsulta = 0;

  String get cepNormalizado => _cepNormalizado;
  bool get consultando => _consultando;
  String? get erro => _erro;

  Future<EnderecoViaCep?> atualizarCep(String valor) async {
    if (_descartada) {
      return null;
    }

    final geracao = ++_geracaoConsulta;
    _cepNormalizado = normalizarCep(valor);
    _erro = null;

    if (_cepNormalizado.length != 8) {
      _consultando = false;
      _notificar();
      return null;
    }

    _consultando = true;
    _notificar();

    try {
      final endereco = await _repository.buscarPorCep(_cepNormalizado);
      if (!_consultaAtual(geracao)) {
        return null;
      }

      _consultando = false;
      _notificar();
      return endereco;
    } on Exception catch (erro) {
      if (!_consultaAtual(geracao)) {
        return null;
      }

      _consultando = false;
      _erro = _mensagemDeErro(erro);
      _notificar();
      return null;
    }
  }

  bool _consultaAtual(int geracao) {
    return !_descartada && geracao == _geracaoConsulta;
  }

  String _mensagemDeErro(Object erro) {
    if (erro is CepNaoEncontradoException) {
      return 'CEP não encontrado.';
    }
    if (erro is CepInvalidoException) {
      return 'CEP inválido.';
    }
    if (erro is ViaCepRespostaInvalidaException) {
      return 'A resposta da consulta de CEP é inválida.';
    }
    return 'Não foi possível consultar o CEP.';
  }

  void _notificar() {
    if (!_descartada) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_descartada) {
      return;
    }
    _descartada = true;
    _geracaoConsulta++;
    super.dispose();
  }
}
