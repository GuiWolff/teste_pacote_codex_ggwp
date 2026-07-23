# Resumo — Correção 5, parte 1: finder único para rolagem até Salvar endereço

## Resultado

Falho. A correção ficou limitada ao helper autorizado e `flutter analyze` foi aprovado, mas `flutter test` ainda encontrou um finder ambíguo nos dois cenários que usam a rolagem. Conforme a política da rodada, não houve nova correção nesta execução e foi criada a próxima rodada isolada.

## Arquivo alterado

- `test/features/home/presentation/pages/endereco_form_page_test.dart`
  - `_tocarEmSalvar` passou a compor o finder a partir do ancestral `FilledButton` do texto `Salvar endereço`, usando o mesmo finder em `scrollUntilVisible` e `tap`.

O resultado não foi único: `scrollUntilVisible` ainda lançou `Bad state: Too many elements`. Não houve alteração de feature, contratos, cenários funcionais, fakes fora desse arquivo ou código de produção. `dart format` não foi executado, conforme proibição explícita.

## Busca por ocorrências semelhantes

Comandos executados:

```txt
rg -n --glob '*.dart' "scrollUntilVisible" test
rg -n --glob '*.dart' "find.text\('Salvar endereço'\)" test
rg -n --glob '*.dart' "_tocarEmSalvar" test
```

Resultados:

- `scrollUntilVisible`: 1 ocorrência em 1 arquivo — `test/features/home/presentation/pages/endereco_form_page_test.dart:129`.
- `find.text('Salvar endereço')`: 1 ocorrência em 1 arquivo — `test/features/home/presentation/pages/endereco_form_page_test.dart:126`.
- `_tocarEmSalvar`: 3 ocorrências em 1 arquivo — duas chamadas (linhas 17 e 110) e a declaração do helper (linha 124).

Todas as ocorrências pertencem ao helper e aos dois cenários explicitamente autorizados. Não há outra ocorrência equivalente no escopo pesquisado; nenhuma alteração fora desse arquivo foi aplicada.

## Validações

| Comando | Resultado | Evidência |
| --- | --- | --- |
| `flutter analyze` | aprovado | `No issues found! (ran in 1.7s)` |
| `flutter test` | falho | 2 falhas em `test/features/home/presentation/pages/endereco_form_page_test.dart`: `exibe campos e valida os campos obrigatórios` e `salva e retorna um endereço válido`. Ambas lançaram `Bad state: Too many elements` em `_tocarEmSalvar` na chamada de `scrollUntilVisible` (linha 129). |
| Buscas de auditoria do slice 4 | não verificável | Não executadas: a política de falha interrompe a rodada após a falha de `flutter test`. |
| `dart format` | não executado | Expressamente proibido pelo prompt. |

## Auditoria e ciclo de vida revisado

Não houve mudança em código de produção, estado, recursos assíncronos, controllers ou propriedade de recursos. O `Completer<EnderecoViaCep>` permanece exclusivamente no cenário de CEP completo, criado e completado pelo próprio teste. Mantém-se o inventário do slice 4: `MyApp` fecha somente o `http.Client` que cria; as pages descartam ViewModels e controllers; resultados tardios são invalidados e a UI verifica `mounted` após operações assíncronas.

Os testes continuam com fakes locais determinísticos, sem rede ou plugins reais.

## Pendência e próxima rodada

Criado `.codex/prompts/home/home-26-07-23-1-correcao_6-parte_1.md`.

A próxima rodada deve ajustar exclusivamente o finder de `_tocarEmSalvar` para um alvo comprovadamente único, registrar a busca por ocorrências equivalentes e repetir `flutter analyze`, `flutter test` e as buscas de auditoria previstas. Nenhuma correção adicional foi aplicada após a falha da suíte.
