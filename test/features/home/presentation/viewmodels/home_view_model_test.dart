import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/viewmodels/home_view_model.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/endereco_storage_repository.dart';

void main() {
  const enderecoSalvo = Endereco(
    cep: '01001000',
    logradouro: 'Praça da Sé',
    numero: '1',
    complemento: '',
    bairro: 'Sé',
    cidade: 'São Paulo',
    uf: 'SP',
  );

  test('carga vazia diferencia o estado sem endereço', () async {
    final repository = _FakeEnderecoStorageRepository();
    final viewModel = HomeViewModel(repository);

    await viewModel.carregar();

    expect(repository.quantidadeLeituras, 1);
    expect(viewModel.status, HomeStatus.vazio);
    expect(viewModel.endereco, isNull);
    expect(viewModel.erro, isNull);
  });

  test('carga salva publica o endereço persistido', () async {
    final repository = _FakeEnderecoStorageRepository()
      ..enderecoLido = enderecoSalvo;
    final viewModel = HomeViewModel(repository);

    await viewModel.carregar();

    expect(viewModel.status, HomeStatus.sucesso);
    expect(viewModel.endereco, same(enderecoSalvo));
    expect(viewModel.erro, isNull);
  });

  test('erro de leitura é exposto como falha funcional', () async {
    final repository = _FakeEnderecoStorageRepository()
      ..erroDeLeitura = Exception('falha controlada');
    final viewModel = HomeViewModel(repository);

    await viewModel.carregar();

    expect(viewModel.status, HomeStatus.falha);
    expect(viewModel.endereco, isNull);
    expect(viewModel.erro, isNotEmpty);
  });

  test('save com sucesso atualiza somente depois da escrita', () async {
    final escritaPendente = Completer<void>();
    final repository = _FakeEnderecoStorageRepository()
      ..escritaPendente = escritaPendente;
    final viewModel = HomeViewModel(repository);

    final salvamento = viewModel.salvar(enderecoSalvo);

    expect(viewModel.endereco, isNull);
    expect(viewModel.salvando, isTrue);
    escritaPendente.complete();
    final sucesso = await salvamento;
    expect(sucesso, isTrue);
    expect(repository.quantidadeEscritas, 1);
    expect(repository.enderecoEscrito, same(enderecoSalvo));
    expect(viewModel.status, HomeStatus.sucesso);
    expect(viewModel.endereco, same(enderecoSalvo));
    expect(viewModel.salvando, isFalse);
  });

  test('carga concluída após dispose não notifica', () async {
    final leituraPendente = Completer<void>();
    final repository = _FakeEnderecoStorageRepository()
      ..enderecoLido = enderecoSalvo
      ..leituraPendente = leituraPendente;
    final viewModel = HomeViewModel(repository);
    var notificacoes = 0;
    viewModel.addListener(() => notificacoes++);

    final carregamento = viewModel.carregar();
    expect(notificacoes, 1);
    viewModel.dispose();
    leituraPendente.complete();

    await carregamento;
    expect(notificacoes, 1);
  });

  test('falha de escrita mantém o endereço atual e informa erro', () async {
    final repository = _FakeEnderecoStorageRepository()
      ..enderecoLido = enderecoSalvo;
    final viewModel = HomeViewModel(repository);
    await viewModel.carregar();
    const novoEndereco = Endereco(
      cep: '20040020',
      logradouro: 'Rua da Assembleia',
      numero: '2',
      complemento: '',
      bairro: 'Centro',
      cidade: 'Rio de Janeiro',
      uf: 'RJ',
    );
    repository.erroDeEscrita = Exception('falha controlada');

    final sucesso = await viewModel.salvar(novoEndereco);

    expect(sucesso, isFalse);
    expect(viewModel.status, HomeStatus.sucesso);
    expect(viewModel.endereco, same(enderecoSalvo));
    expect(viewModel.erro, isNotEmpty);
    expect(viewModel.salvando, isFalse);
  });
}

class _FakeEnderecoStorageRepository implements EnderecoStorageRepository {
  Endereco? enderecoLido;
  Endereco? enderecoEscrito;
  Object? erroDeLeitura;
  Object? erroDeEscrita;
  Completer<void>? leituraPendente;
  Completer<void>? escritaPendente;
  int quantidadeLeituras = 0;
  int quantidadeEscritas = 0;

  @override
  Future<Endereco?> lerEndereco() async {
    quantidadeLeituras++;
    final leitura = leituraPendente;
    if (leitura != null) {
      await leitura.future;
    }
    final erro = erroDeLeitura;
    if (erro != null) {
      throw erro;
    }
    return enderecoLido;
  }

  @override
  Future<void> salvarEndereco(Endereco endereco) async {
    quantidadeEscritas++;
    final escrita = escritaPendente;
    if (escrita != null) {
      await escrita.future;
    }
    final erro = erroDeEscrita;
    if (erro != null) {
      throw erro;
    }
    enderecoEscrito = endereco;
  }
}
