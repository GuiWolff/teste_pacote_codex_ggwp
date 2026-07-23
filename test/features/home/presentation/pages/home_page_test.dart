import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/pages/home_page.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/endereco_storage_repository.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

void main() {
  testWidgets('mostra carregamento e estado vazio com ação de novo endereço',
      (tester) async {
    final storage = _StorageFake();

    await tester.pumpWidget(_app(storage));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Você ainda não cadastrou um endereço.'), findsOneWidget);
    expect(find.text('Novo endereço'), findsOneWidget);
  });

  testWidgets('mostra o endereço salvo de forma detalhada', (tester) async {
    final storage = _StorageFake(endereco: _endereco);

    await tester.pumpWidget(_app(storage));
    await tester.pumpAndSettle();

    expect(find.text('Rua das Flores, 42'), findsOneWidget);
    expect(find.text('Apto. 12'), findsOneWidget);
    expect(find.text('Centro'), findsOneWidget);
    expect(find.text('São Paulo/SP'), findsOneWidget);
    expect(find.text('CEP 01001-000'), findsOneWidget);
    expect(find.text('Editar endereço'), findsOneWidget);
  });

  testWidgets('permite tentar novamente após falha de carga', (tester) async {
    final storage = _StorageFake(falharLeitura: true);

    await tester.pumpWidget(_app(storage));
    await tester.pumpAndSettle();
    expect(find.text('Tentar novamente'), findsOneWidget);

    storage.falharLeitura = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Novo endereço'), findsOneWidget);
  });

  testWidgets('abre formulário para novo endereço', (tester) async {
    final storage = _StorageFake();
    await tester.pumpWidget(_app(storage));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo endereço'));
    await tester.pumpAndSettle();
    expect(find.text('Cadastro de endereço'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('abre formulário para edição do endereço salvo', (tester) async {
    await tester.pumpWidget(_app(_StorageFake(endereco: _endereco)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Editar endereço'));
    await tester.pumpAndSettle();
    expect(find.text('Cadastro de endereço'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField).at(2)).controller!.text,
      '42',
    );
  });

}

Widget _app(_StorageFake storage) {
  return MaterialApp(
    home: HomePage(
      enderecoStorageRepository: storage,
      viaCepRepository: _ViaCepFake(),
    ),
  );
}

const _endereco = Endereco(
  cep: '01001000',
  logradouro: 'Rua das Flores',
  numero: '42',
  complemento: 'Apto. 12',
  bairro: 'Centro',
  cidade: 'São Paulo',
  uf: 'SP',
);

class _StorageFake implements EnderecoStorageRepository {
  _StorageFake({this.endereco, this.falharLeitura = false});

  Endereco? endereco;
  bool falharLeitura;

  @override
  Future<Endereco?> lerEndereco() async {
    if (falharLeitura) {
      throw Exception('falha');
    }
    return endereco;
  }

  @override
  Future<void> salvarEndereco(Endereco novoEndereco) async {
    endereco = novoEndereco;
  }
}

class _ViaCepFake implements ViaCepRepository {
  @override
  Future<EnderecoViaCep> buscarPorCep(String cep) async => throw UnimplementedError();
}
