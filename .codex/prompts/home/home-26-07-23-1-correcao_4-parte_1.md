# Correção 4 — parte 1: escopo do `Completer` no teste de consulta ViaCEP

## Contexto

Esta rodada foi criada após `.codex/prompts/home/home-26-07-23-1-correcao_3-parte_1.md`. Antes de alterar arquivos, leia:

- `.codex/prompts/home/home-26-07-23-1.md`
- `.codex/prompts/home/home-26-07-23-1-parte_4-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_1-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_2-parte_1-resumo.md`
- `.codex/prompts/home/home-26-07-23-1-correcao_3-parte_1-resumo.md`

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: correção localizada do escopo de um fake assíncrono em widget test, seguida de revalidação integral acumulada.

## Falha de origem

`flutter analyze` falhou com `undefined_identifier` em `test/features/home/presentation/pages/endereco_form_page_test.dart:39`: o `Completer<EnderecoViaCep>` e a injeção de `resposta.future` foram adicionados ao cenário `CEP incompleto não consulta o repository`, mas `resposta.complete(...)` é chamado no cenário `oito dígitos consultam e preenchem campos`.

## Objetivo

Corrigir exclusivamente o escopo do fake assíncrono nos testes do formulário, sem alterar a feature, contratos, cenários funcionais, fakes fora desse arquivo ou código de produção.

## Implementação autorizada

- Restaurar `_ViaCepFake()` no cenário `CEP incompleto não consulta o repository`.
- Criar o `Completer<EnderecoViaCep>` e injetar `resposta.future` exclusivamente no cenário `oito dígitos consultam e preenchem campos` antes da interação com o CEP.
- Preservar o controle determinístico do carregamento: confirmar `LinearProgressIndicator`, completar o `Completer` com o endereço padrão e confirmar o preenchimento.
- Manter os dois toques em `Salvar endereço` após `scrollUntilVisible` e preservar fakes determinísticos, sem rede ou plugins reais.
- Depois da correção, pesquisar os padrões de `Completer<EnderecoViaCep>`, toques em `Salvar endereço` e expectativas de `LinearProgressIndicator` com `rg`; registrar comando, quantidade e arquivos e corrigir somente ocorrências equivalentes dentro do escopo desta rodada.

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

Se qualquer validação falhar, registrar comando, erro essencial e arquivos relevantes em um resumo e criar `home-26-07-23-1-correcao_5-parte_N.md`; não corrigir novamente na mesma execução.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-correcao_4-parte_1-resumo.md` com arquivos alterados, busca por ocorrências semelhantes, comandos/resultados, auditoria, ciclo de vida revisado, pendências e eventual próxima rodada.
