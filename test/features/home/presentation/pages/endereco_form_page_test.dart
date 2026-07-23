import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco.dart';
import 'package:teste_pacote_codex_ggwp/features/home/models/endereco_via_cep.dart';
import 'package:teste_pacote_codex_ggwp/features/home/presentation/pages/endereco_form_page.dart';
import 'package:teste_pacote_codex_ggwp/features/home/repositories/via_cep_repository.dart';

void main() {
  testWidgets('exibe campos e valida os campos obrigatórios', (tester) async {
    await tester.pumpWidget(_app(_ViaCepFake()));

    for (final label in [
      'CEP',
      'Logradouro',
      'Número',
      'Complemento',
      'Bairro',
      'Cidade',
      'UF',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await _tocarEmSalvar(tester);
    await tester.pump();
    expect(find.text('Informe um CEP com 8 dígitos.'), findsOneWidget);
  });

  testWidgets('CEP incompleto não consulta o repository', (tester) async {
    final repository = _ViaCepFake();
    await tester.pumpWidget(_app(repository));

    await tester.enterText(find.byType(TextFormField).at(0), '1234');
    await tester.pump();
    expect(repository.consultas, 0);
  });

  testWidgets('oito dígitos consultam e preenchem campos', (tester) async {
    final resposta = Completer<EnderecoViaCep>();
    final repository = _ViaCepFake(resposta: resposta.future);
    await tester.pumpWidget(_app(repository));

    await tester.enterText(find.byType(TextFormField).at(0), '01001000');
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    resposta.complete(_ViaCepFake.enderecoPadrao);
    await tester.pumpAndSettle();

    expect(repository.consultas, 1);
    expect(_valorDoCampo(tester, 1), 'Rua nova');
    expect(_valorDoCampo(tester, 4), 'Centro');
  });

  testWidgets(
    'resposta com strings vazias limpa campos mapeados e preserva número',
    (tester) async {
      final repository = _ViaCepFake(respostaVazia: true);
      await tester.pumpWidget(_app(repository));
      await tester.enterText(find.byType(TextFormField).at(1), 'Valor antigo');
      await tester.enterText(find.byType(TextFormField).at(2), '99');
      await tester.enterText(find.byType(TextFormField).at(3), 'Bloco antigo');
      await tester.enterText(find.byType(TextFormField).at(4), 'Bairro antigo');
      await tester.enterText(find.byType(TextFormField).at(5), 'Cidade antiga');
      await tester.enterText(find.byType(TextFormField).at(6), 'SP');

      await tester.enterText(find.byType(TextFormField).at(0), '01001000');
      await tester.pumpAndSettle();

      expect(_valorDoCampo(tester, 1), isEmpty);
      expect(_valorDoCampo(tester, 2), '99');
      expect(_valorDoCampo(tester, 3), isEmpty);
      expect(_valorDoCampo(tester, 4), isEmpty);
      expect(_valorDoCampo(tester, 5), isEmpty);
      expect(_valorDoCampo(tester, 6), isEmpty);
    },
  );

  testWidgets('mostra erro funcional da consulta', (tester) async {
    final repository = _ViaCepFake(falhar: true);
    await tester.pumpWidget(_app(repository));

    await tester.enterText(find.byType(TextFormField).at(0), '01001000');
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível consultar o CEP.'), findsOneWidget);
  });

  testWidgets('salva e retorna um endereço válido', (tester) async {
    Endereco? resultado;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              resultado = await Navigator.of(context).push<Endereco>(
                MaterialPageRoute(
                  builder: (_) =>
                      EnderecoFormPage(viaCepRepository: _ViaCepFake()),
                ),
              );
            },
            child: const Text('Abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    final campos = find.byType(TextFormField);
    for (final entrada in <int, String>{
      0: '01001000',
      1: 'Rua nova',
      2: '10',
      4: 'Centro',
      5: 'São Paulo',
      6: 'SP',
    }.entries) {
      await tester.enterText(campos.at(entrada.key), entrada.value);
    }
    await _tocarEmSalvar(tester);
    await tester.pumpAndSettle();

    expect(resultado, isNotNull);
    expect(resultado!.numero, '10');
    expect(resultado!.cep, '01001000');
  });
}

Widget _app(_ViaCepFake repository) {
  return MaterialApp(home: EnderecoFormPage(viaCepRepository: repository));
}

Future<void> _tocarEmSalvar(WidgetTester tester) async {
  final salvar = find.widgetWithText(FilledButton, 'Salvar endereço');
  expect(salvar, findsOneWidget);
  await tester.ensureVisible(salvar);
  await tester.pumpAndSettle();
  await tester.tap(salvar);
}

String _valorDoCampo(WidgetTester tester, int indice) {
  return tester
      .widget<TextFormField>(find.byType(TextFormField).at(indice))
      .controller!
      .text;
}

class _ViaCepFake implements ViaCepRepository {
  _ViaCepFake({this.respostaVazia = false, this.falhar = false, this.resposta});

  final bool respostaVazia;
  final bool falhar;
  final Future<EnderecoViaCep>? resposta;
  int consultas = 0;

  static const enderecoPadrao = EnderecoViaCep(
    cep: '01001000',
    logradouro: 'Rua nova',
    complemento: '',
    bairro: 'Centro',
    cidade: 'São Paulo',
    uf: 'SP',
  );

  @override
  Future<EnderecoViaCep> buscarPorCep(String cep) async {
    consultas++;
    if (falhar) {
      throw Exception('falha');
    }
    if (resposta != null) {
      return resposta!;
    }
    if (respostaVazia) {
      return const EnderecoViaCep(
        cep: '01001000',
        logradouro: '',
        complemento: '',
        bairro: '',
        cidade: '',
        uf: '',
      );
    }
    return enderecoPadrao;
  }
}
