import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/endereco_storage_repository.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';
import 'package:teste_pacote_codex_ggwp/main.dart';

void main() {
  testWidgets('inicia a Home com estado vazio sem rede ou plugin reais',
      (tester) async {
    await tester.pumpWidget(
      MyApp(
        enderecoStorageRepository: _EnderecoStorageFake(),
        viaCepRepository: _ViaCepFake(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Meu endereço'), findsOneWidget);
    expect(find.text('Você ainda não cadastrou um endereço.'), findsOneWidget);
    expect(find.text('Novo endereço'), findsOneWidget);
  });
}

class _EnderecoStorageFake implements EnderecoStorageRepository {
  @override
  Future<Endereco?> lerEndereco() async => null;

  @override
  Future<void> salvarEndereco(Endereco endereco) async {}
}

class _ViaCepFake implements ViaCepRepository {
  @override
  Future<EnderecoViaCep> buscarPorCep(String cep) async =>
      throw UnimplementedError();
}
