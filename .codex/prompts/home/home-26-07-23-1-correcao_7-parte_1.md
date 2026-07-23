# Correção 7 — parte 1: alvo verificavelmente único para rolagem até Salvar endereço

## Contexto

Esta rodada foi criada após `.codex/prompts/home/home-26-07-23-1-correcao_6-parte_1.md`. Antes de alterar arquivos, leia:

- `.codex/prompts/home/home-26-07-23-1.md`
- `.codex/prompts/home/home-26-07-23-1-parte_4-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_1-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_2-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_3-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_4-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_5-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_6-parte_1-resumo.md`

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: correção localizada do alvo de rolagem em helper de widget test, seguida de revalidação integral acumulada.

## Falha de origem

`flutter analyze` foi aprovado, mas `flutter test` falhou em `test/features/home/presentation/pages/endereco_form_page_test.dart` nos cenários `exibe campos e valida os campos obrigatórios` e `salva e retorna um endereço válido`. O helper `_tocarEmSalvar` passou `find.byType(FilledButton).last` a `scrollUntilVisible`, mas `WidgetController.scrollUntilVisible` ainda lançou `Bad state: Too many elements`. O alvo precisa avaliar exatamente um elemento antes da rolagem.

## Objetivo

Corrigir exclusivamente o finder usado pelo helper `_tocarEmSalvar` nos testes do formulário, para que ele seja comprovadamente único antes de `scrollUntilVisible` e mantenha o toque no botão `Salvar endereço` correto, sem alterar a feature, contratos, cenários funcionais, fakes fora desse arquivo ou código de produção.

## Implementação autorizada

- Ajustar somente `_tocarEmSalvar` em `test/features/home/presentation/pages/endereco_form_page_test.dart`; usar uma composição de finder que identifique unicamente o botão do formulário e, se necessário, uma asserção local que comprove `findsOneWidget` antes da rolagem.
- Preservar os dois toques em `Salvar endereço` após `scrollUntilVisible`, o `Completer<EnderecoViaCep>` exclusivamente no cenário de CEP completo e todos os fakes determinísticos, sem rede ou plugins reais.
- Depois da correção, pesquisar os padrões de `scrollUntilVisible`, `find.text('Salvar endereço')` e `_tocarEmSalvar` com `rg`; registrar comando, quantidade e arquivos e corrigir somente ocorrências equivalentes dentro do escopo desta rodada.

## Validações finais desta rodada

1. Executar `flutter analyze`.
2. Executar `flutter test` se a análise for aprovada.
3. Executar as buscas de auditoria do slice 4:

   ```txt
   rg -n "MyHomePage|_counter|_incrementCounter|Counter increments" lib test
   rg -n "package:http|shared_preferences" lib/features/home/presentation
   rg -n 'TextEditingController|onChanged|dispose\\(|mounted|close\\(' lib/features/home lib/main.dart
   rg -n "home_page-contrato|endereco_form_page-contrato" .codex/prompts/home lib/features/home
   ```

4. Não executar `dart format`.

## Política de falha

Se qualquer validação falhar, registrar comando, erro essencial e arquivos relevantes em um resumo e criar `home-26-07-23-1-correcao_8-parte_N.md`; não corrigir novamente na mesma execução.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-correcao_7-parte_1-resumo.md` com arquivos alterados, busca por ocorrências semelhantes, comandos/resultados, auditoria, ciclo de vida revisado, pendências e eventual próxima rodada.
