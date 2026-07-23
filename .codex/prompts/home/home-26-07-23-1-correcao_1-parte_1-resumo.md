# Resumo — Correção 1, parte 1: escopo dos helpers de widget test

## Resultado

Correção parcial. Os helpers locais `_app`, usados antes de suas declarações, foram movidos para escopo de biblioteca e renomeados para `app` nos dois testes de páginas. A análise eliminou os erros originais, mas identificou dois novos lints de visibilidade; conforme a política da rodada, não houve nova correção nesta execução.

## Arquivos alterados

- `test/features/home/presentation/pages/endereco_form_page_test.dart`
- `test/features/home/presentation/pages/home_page_test.dart`

Em ambos, os usos passaram a chamar o helper de biblioteca `app`, preservando os mesmos fakes e cenários de teste.

## Busca por ocorrências semelhantes

Comando executado:

```txt
rg -n "Widget _[A-Za-z0-9]+\(" test
```

Resultado: 0 ocorrências em 0 arquivos (saída vazia; código 1 do `rg` por ausência de correspondências). Portanto, não há outro helper com esse padrão privado a corrigir no escopo desta rodada.

## Validações

| Comando | Resultado | Evidência |
| --- | --- | --- |
| `flutter analyze` | falho | 2 infos `library_private_types_in_public_api`: `app` é público e recebe `_ViaCepFake` em `endereco_form_page_test.dart:116` e `_StorageFake` em `home_page_test.dart:76`. Os 10 erros `referenced_before_declaration` e os 2 lints `no_leading_underscores_for_local_identifiers` da rodada anterior não reapareceram. |
| `flutter test` | não verificável | Não executado: a política determina interromper após falha de `flutter analyze`. |
| Buscas de auditoria do slice 4 | não verificável | Não executadas: a política determina interromper após a falha de validação. |
| `dart format` | não executado | Expressamente proibido pelo prompt. |

## Auditoria e ciclo de vida revisado

Não houve mudança de código de produção, estado, recursos assíncronos, controllers ou propriedade de recursos. Permanecem válidos o inventário de ciclo de vida do slice 4: `MyApp` possui e fecha o `http.Client` criado internamente; pages possuem e descartam ViewModels e controllers; repositories injetados pertencem ao chamador.

Os testes continuam determinísticos, com fakes locais e sem rede ou plugin reais.

## Pendência e próxima rodada

Criado `.codex/prompts/home/home-26-07-23-1-correcao_2-parte_1.md`.

A próxima rodada deve tornar os helpers de biblioteca privados (ou evitar tipos privados em API pública), sem retorná-los a `main`, e então repetir `flutter analyze`, `flutter test` e as buscas de auditoria previstas.
