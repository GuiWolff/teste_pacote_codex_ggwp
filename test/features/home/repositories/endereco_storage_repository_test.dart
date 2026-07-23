import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/endereco_storage_repository.dart';

void main() {
  test('fake do contrato retorna ausência, salva, lê e substitui o endereço', () async {
    final storage = _FakeEnderecoStorageRepository();
    const primeiro = Endereco(
      cep: '01001000',
      logradouro: 'Praça da Sé',
      numero: '1',
      complemento: '',
      bairro: 'Sé',
      cidade: 'São Paulo',
      uf: 'SP',
    );
    const segundo = Endereco(
      cep: '20040020',
      logradouro: 'Rua da Assembleia',
      numero: '2',
      complemento: '',
      bairro: 'Centro',
      cidade: 'Rio de Janeiro',
      uf: 'RJ',
    );

    expect(await storage.lerEndereco(), isNull);
    await storage.salvarEndereco(primeiro);
    expect((await storage.lerEndereco())?.cep, primeiro.cep);
    await storage.salvarEndereco(segundo);
    expect((await storage.lerEndereco())?.cep, segundo.cep);
  });
}

class _FakeEnderecoStorageRepository implements EnderecoStorageRepository {
  Endereco? _endereco;

  @override
  Future<Endereco?> lerEndereco() async => _endereco;

  @override
  Future<void> salvarEndereco(Endereco endereco) async {
    _endereco = endereco;
  }
}
