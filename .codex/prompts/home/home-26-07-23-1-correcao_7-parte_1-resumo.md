# Resumo — Correção 7, parte 1: alvo verificavelmente único para rolagem até Salvar endereço

## Resultado

Falho. A correção foi limitada exclusivamente ao helper `_tocarEmSalvar` e `flutter analyze` foi aprovado, mas `flutter test` continuou falhando nos dois cenários que exigem rolagem. Conforme a política da rodada, não houve nova correção nesta execução e foi criada a rodada isolada seguinte.

## Arquivo alterado

- `test/features/home/presentation/pages/endereco_form_page_test.dart`
  - `_tocarEmSalvar` passou a usar `find.widgetWithText(FilledButton, 'Salvar endereço')` e a confirmar `expect(salvar, findsOneWidget)` antes de passá-lo a `scrollUntilVisible` e a `tap`.

Foram preservados os dois toques após a rolagem, o `Completer<EnderecoViaCep>` apenas no cenário de CEP completo, os fakes determinísticos e a ausência de rede ou plugins reais. Não foram alterados feature, contratos, cenários funcionais, fakes externos ao arquivo ou código de produção. `dart format` não foi executado, conforme proibição explícita.

## Busca por ocorrências semelhantes

Comandos executados:

```txt
rg -n --glob '*.dart' "scrollUntilVisible" test
rg -n --glob '*.dart' "find.text\\('Salvar endereço'\\)" test
rg -n --glob '*.dart' "_tocarEmSalvar" test
```

Resultados:

- `scrollUntilVisible`: 1 ocorrência em 1 arquivo — `test/features/home/presentation/pages/endereco_form_page_test.dart:127`.
- `find.text('Salvar endereço')`: 0 ocorrências em 0 arquivos (saída vazia; código 1 do `rg`).
- `_tocarEmSalvar`: 3 ocorrências em 1 arquivo — duas chamadas (linhas 17 e 110) e a declaração do helper (linha 124), todas em `test/features/home/presentation/pages/endereco_form_page_test.dart`.

Todas as ocorrências equivalentes pertencem ao helper e aos dois cenários explicitamente autorizados. Não houve alteração fora desse arquivo.

## Validações

| Comando | Resultado | Evidência |
| --- | --- | --- |
| `flutter analyze` | aprovado | `No issues found! (ran in 1.6s)` |
| `flutter test` | falho | 2 falhas em `test/features/home/presentation/pages/endereco_form_page_test.dart`: `exibe campos e valida os campos obrigatórios` e `salva e retorna um endereço válido`. Ambas lançaram `Bad state: Too many elements` em `_tocarEmSalvar` na chamada de `scrollUntilVisible` (linha 127), apesar de `expect(salvar, findsOneWidget)` ter sido executado antes da rolagem. |
| Buscas de auditoria do slice 4 | não verificável | Não executadas: a política de falha interrompe a rodada após `flutter test` falho. |
| `dart format` | não executado | Expressamente proibido pelo prompt. |

## Auditoria e ciclo de vida revisado

Não houve mudança em código de produção, estado, controllers ou propriedade de recursos. O `Completer<EnderecoViaCep>` permanece exclusivamente no cenário de CEP completo; é criado e completado pelo próprio teste, e o fake apenas devolve o `Future` injetado, sem recurso a descartar ou cancelar. Mantém-se o inventário do slice 4: `MyApp` fecha somente o `http.Client` que cria; as pages descartam ViewModels e controllers; resultados tardios são invalidados e a UI verifica `mounted` após operações assíncronas.

Os testes permanecem com fakes locais determinísticos, sem rede ou plugins reais.

## Pendência e próxima rodada

Criado `.codex/prompts/home/home-26-07-23-1-correcao_8-parte_1.md`.

A próxima rodada deve ajustar exclusivamente o finder de `_tocarEmSalvar` para um alvo estável e estritamente único durante `scrollUntilVisible`, registrar a busca por ocorrências equivalentes e repetir `flutter analyze`, `flutter test` e as buscas de auditoria previstas. Nenhuma correção adicional foi aplicada após a falha da suíte.
