import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/viewmodels/endereco_form_view_model.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

void main() {
  const endereco = EnderecoViaCep(
    cep: '01001-000',
    logradouro: 'Praça da Sé',
    complemento: '',
    bairro: 'Sé',
    cidade: 'São Paulo',
    uf: 'SP',
  );

  test('CEP incompleto não chama o repository', () async {
    final repository = _FakeViaCepRepository((_) async => endereco);
    final viewModel = EnderecoFormViewModel(repository);

    final resultado = await viewModel.atualizarCep('01001-00');

    expect(resultado, isNull);
    expect(repository.cepsConsultados, isEmpty);
    expect(viewModel.consultando, isFalse);
  });

  test('oito dígitos normalizados chamam o repository uma vez', () async {
    final repository = _FakeViaCepRepository((_) async => endereco);
    final viewModel = EnderecoFormViewModel(repository);

    final resultado = await viewModel.atualizarCep('01001-000');

    expect(resultado, same(endereco));
    expect(repository.cepsConsultados, ['01001000']);
    expect(viewModel.consultando, isFalse);
    expect(viewModel.erro, isNull);
  });

  test('erro controlado é exposto sem devolver endereço', () async {
    final repository = _FakeViaCepRepository(
      (_) => Future<EnderecoViaCep>.error(
        const CepNaoEncontradoException(),
      ),
    );
    final viewModel = EnderecoFormViewModel(repository);

    final resultado = await viewModel.atualizarCep('01001000');

    expect(resultado, isNull);
    expect(viewModel.consultando, isFalse);
    expect(viewModel.erro, 'CEP não encontrado.');
  });

  test('corrida aplica somente a segunda consulta, concluída primeiro', () async {
    final primeira = Completer<EnderecoViaCep>();
    final segunda = Completer<EnderecoViaCep>();
    const enderecoMaisRecente = EnderecoViaCep(
      cep: '20040-020',
      logradouro: 'Rua da Assembleia',
      complemento: '',
      bairro: 'Centro',
      cidade: 'Rio de Janeiro',
      uf: 'RJ',
    );
    final repository = _FakeViaCepRepository((cep) {
      return cep == '01001000' ? primeira.future : segunda.future;
    });
    final viewModel = EnderecoFormViewModel(repository);

    final resultadoPrimeiro = viewModel.atualizarCep('01001000');
    final resultadoSegundo = viewModel.atualizarCep('20040020');
    segunda.complete(enderecoMaisRecente);

    expect(await resultadoSegundo, same(enderecoMaisRecente));
    primeira.complete(endereco);
    expect(await resultadoPrimeiro, isNull);
    expect(viewModel.cepNormalizado, '20040020');
  });

  test('CEP incompleto invalida resposta tardia em andamento', () async {
    final resposta = Completer<EnderecoViaCep>();
    final repository = _FakeViaCepRepository((_) => resposta.future);
    final viewModel = EnderecoFormViewModel(repository);

    final resultadoPendente = viewModel.atualizarCep('01001000');
    expect(viewModel.consultando, isTrue);
    await viewModel.atualizarCep('0100100');
    expect(viewModel.consultando, isFalse);
    resposta.complete(endereco);

    expect(await resultadoPendente, isNull);
    expect(viewModel.cepNormalizado, '0100100');
  });

  test('resposta com strings vazias é preservada sem filtragem', () async {
    const enderecoVazio = EnderecoViaCep(
      cep: '',
      logradouro: '',
      complemento: '',
      bairro: '',
      cidade: '',
      uf: '',
    );
    final repository = _FakeViaCepRepository((_) async => enderecoVazio);
    final viewModel = EnderecoFormViewModel(repository);

    final resultado = await viewModel.atualizarCep('01001000');

    expect(resultado, same(enderecoVazio));
    expect(resultado?.logradouro, isEmpty);
    expect(resultado?.cidade, isEmpty);
  });

  test('conclusão após dispose não notifica nem devolve resultado', () async {
    final resposta = Completer<EnderecoViaCep>();
    final repository = _FakeViaCepRepository((_) => resposta.future);
    final viewModel = EnderecoFormViewModel(repository);
    var notificacoes = 0;
    viewModel.addListener(() => notificacoes++);

    final resultadoPendente = viewModel.atualizarCep('01001000');
    expect(notificacoes, 1);
    viewModel.dispose();
    resposta.complete(endereco);

    expect(await resultadoPendente, isNull);
    expect(notificacoes, 1);
  });
}

class _FakeViaCepRepository implements ViaCepRepository {
  _FakeViaCepRepository(this._buscar);

  final Future<EnderecoViaCep> Function(String cep) _buscar;
  final List<String> cepsConsultados = [];

  @override
  Future<EnderecoViaCep> buscarPorCep(String cep) {
    cepsConsultados.add(cep);
    return _buscar(cep);
  }
}
