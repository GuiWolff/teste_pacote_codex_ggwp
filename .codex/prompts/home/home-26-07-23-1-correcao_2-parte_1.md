# Correção 2 — parte 1: privacidade dos helpers de widget test

## Contexto

Esta rodada foi criada após a correção 1, parte 1. Antes de alterar arquivos, leia:

- `.codex/prompts/home/home-26-07-23-1.md`
- `.codex/prompts/home/home-26-07-23-1-parte_4-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_1-parte_1-resumo.md`

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: ajuste localizado em helpers de testes, seguido da revalidação integral acumulada.

## Falha de origem

Após mover os helpers de construção de app para escopo de biblioteca, `flutter analyze` informou `library_private_types_in_public_api` porque `app` é público e recebe `_ViaCepFake` ou `_StorageFake` privados, nos arquivos:

- `test/features/home/presentation/pages/endereco_form_page_test.dart`
- `test/features/home/presentation/pages/home_page_test.dart`

## Objetivo

Corrigir exclusivamente a visibilidade dos helpers de construção de app nesses dois testes, sem alterar cenários, fakes, feature ou contratos.

## Implementação autorizada

- Tornar cada helper de biblioteca privado (por exemplo, `_app`) e ajustar exclusivamente seus usos, ou usar assinatura pública sem tipo privado exposto.
- Manter os helpers em escopo de biblioteca; não os mover de volta para dentro de `main`.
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

Se qualquer validação falhar, registrar comando, erro essencial e arquivos relevantes em um resumo e criar `home-26-07-23-1-correcao_3-parte_N.md`; não corrigir novamente na mesma execução.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-correcao_2-parte_1-resumo.md` com arquivos alterados, busca por ocorrências semelhantes, comandos/resultados, auditoria, ciclo de vida revisado, pendências e eventual próxima rodada.
