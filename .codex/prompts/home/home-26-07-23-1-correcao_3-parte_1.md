# Correção 3 — parte 1: estabilidade dos testes do formulário de endereço

## Contexto

Esta rodada foi criada após `.codex/prompts/home/home-26-07-23-1-correcao_2-parte_1.md`. Antes de alterar arquivos, leia:

- `.codex/prompts/home/home-26-07-23-1.md`
- `.codex/prompts/home/home-26-07-23-1-parte_4-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_1-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_2-parte_1-resumo.md`

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: ajuste localizado de interação e sincronização em widget tests, seguido da revalidação integral acumulada.

## Falha de origem

Após a correção de visibilidade dos helpers, `flutter analyze` foi aprovado, mas `flutter test` falhou em três cenários de `test/features/home/presentation/pages/endereco_form_page_test.dart`:

- `exibe campos e valida os campos obrigatórios`: o toque em `Salvar endereço` ocorreu fora dos limites verticais da tela de teste e a mensagem de validação não foi exibida;
- `oito dígitos consultam e preenchem campos`: o `LinearProgressIndicator` não estava presente no instante da expectativa;
- `salva e retorna um endereço válido`: o toque em `Salvar endereço` ocorreu fora dos limites verticais e o resultado permaneceu nulo.

## Objetivo

Corrigir exclusivamente a estabilidade e a interação desses três widget tests, sem alterar a feature, contratos, fakes, cenários funcionais ou código de produção.

## Implementação autorizada

- Ajustar os testes para trazer o botão de salvar à área visível antes do toque, preservando a interação semântica com a UI.
- Sincronizar a expectativa de carregamento do ViaCEP de modo determinístico, sem pressupor que um fake assíncrono permaneça pendente por um frame.
- Manter fakes determinísticos, sem rede ou plugins reais.
- Não alterar o comportamento da página nem relaxar as expectativas funcionais.
- Depois da correção, pesquisar o padrão equivalente de toques em `Salvar endereço` e de expectativas de `LinearProgressIndicator` nos widget tests com `rg`; registrar comando, quantidade e arquivos e corrigir somente ocorrências equivalentes dentro do escopo desta rodada.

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

Se qualquer validação falhar, registrar comando, erro essencial e arquivos relevantes em um resumo e criar `home-26-07-23-1-correcao_4-parte_N.md`; não corrigir novamente na mesma execução.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-correcao_3-parte_1-resumo.md` com arquivos alterados, busca por ocorrências semelhantes, comandos/resultados, auditoria, ciclo de vida revisado, pendências e eventual próxima rodada.
