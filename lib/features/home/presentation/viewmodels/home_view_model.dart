import 'package:flutter/foundation.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/endereco_storage_repository.dart';

enum HomeStatus { inicial, carregando, vazio, sucesso, falha }

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository);

  final EnderecoStorageRepository _repository;

  HomeStatus _status = HomeStatus.inicial;
  Endereco? _endereco;
  String? _erro;
  bool _salvando = false;
  bool _descartada = false;
  int _versaoOperacao = 0;

  HomeStatus get status => _status;
  Endereco? get endereco => _endereco;
  String? get erro => _erro;
  bool get salvando => _salvando;

  Future<void> carregar() async {
    if (_descartada) {
      return;
    }

    final versao = ++_versaoOperacao;
    _status = HomeStatus.carregando;
    _erro = null;
    _salvando = false;
    _notificar();

    try {
      final endereco = await _repository.lerEndereco();
      if (!_operacaoAtual(versao)) {
        return;
      }

      _endereco = endereco;
      _status = endereco == null ? HomeStatus.vazio : HomeStatus.sucesso;
      _notificar();
    } on Exception {
      if (!_operacaoAtual(versao)) {
        return;
      }

      _status = HomeStatus.falha;
      _erro = 'Não foi possível carregar o endereço salvo.';
      _notificar();
    }
  }

  Future<bool> salvar(Endereco endereco) async {
    if (_descartada) {
      return false;
    }

    final versao = ++_versaoOperacao;
    _salvando = true;
    _erro = null;
    _notificar();

    try {
      await _repository.salvarEndereco(endereco);
      if (!_operacaoAtual(versao)) {
        return false;
      }

      _endereco = endereco;
      _status = HomeStatus.sucesso;
      _salvando = false;
      _notificar();
      return true;
    } on Exception {
      if (!_operacaoAtual(versao)) {
        return false;
      }

      _salvando = false;
      _erro = 'Não foi possível salvar o endereço.';
      _notificar();
      return false;
    }
  }

  bool _operacaoAtual(int versao) {
    return !_descartada && versao == _versaoOperacao;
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
    _versaoOperacao++;
    super.dispose();
  }
}
