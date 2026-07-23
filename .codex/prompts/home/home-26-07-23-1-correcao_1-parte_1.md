# Correção 1 — parte 1: escopo dos helpers de widget test

## Contexto

Esta correção foi criada pelo slice 4 após falha de `flutter analyze`. Execute somente depois de ler:

- `.codex/prompts/home/home-26-07-23-1.md`
- `.codex/prompts/home/home-26-07-23-1-parte_4-resumo.md`
- os resumos dos slices 1, 2 e 3.

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: a correção é localizada nos testes de páginas e exige revalidar a suíte acumulada.

## Falha de origem

`flutter analyze` apontou `referenced_before_declaration` em usos de `_app` nos arquivos:

- `test/features/home/presentation/pages/endereco_form_page_test.dart`
- `test/features/home/presentation/pages/home_page_test.dart`

Os helpers foram declarados dentro de `main`, depois dos `testWidgets`; em Dart isso cria variáveis locais não disponíveis nos usos anteriores. O lint também apontou `no_leading_underscores_for_local_identifiers` nesses helpers.

## Objetivo

Corrigir exclusivamente a organização dos helpers de construção de app nos dois testes de páginas, sem mudar o comportamento da feature ou seus contratos.

## Implementação autorizada

- Mover os helpers para escopo de biblioteca ou declará-los antes de todos os usos, usando nomes compatíveis com os lints.
- Ajustar somente referências necessárias nesses dois arquivos.
- Manter fakes determinísticos e não introduzir rede ou plugin reais.
- Depois da correção, pesquisar o padrão equivalente com:

  ```txt
  rg -n "Widget _[A-Za-z0-9]+\(" test
  ```

  Registrar quantidade e arquivos encontrados; corrigir apenas ocorrências com o mesmo problema de escopo/lint dentro do escopo desta rodada.

## Validações finais desta rodada

1. Executar `flutter analyze`.
2. Executar `flutter test` se a análise for aprovada.
3. Executar as buscas de auditoria do slice 4:

   ```txt
   rg -n "MyHomePage|_counter|_incrementCounter|Counter increments" lib test
   rg -n "package:http|shared_preferences" lib/features/home/presentation
   rg -n "TextEditingController|onChanged|dispose\\(|mounted|close\\(" lib/features/home lib/main.dart
   rg -n "home_page-contrato|endereco_form_page-contrato" .codex/prompts/home lib/features/home
   ```

4. Não executar `dart format`.

## Política de falha

Se qualquer validação falhar, registrar comando, erro essencial e arquivos relevantes em um resumo e criar `home-26-07-23-1-correcao_2-parte_N.md`; não corrigir novamente na mesma execução.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-correcao_1-parte_1-resumo.md` com arquivos alterados, busca por ocorrências semelhantes, comandos/resultados, auditoria, ciclo de vida revisado, pendências e eventual próxima rodada.
