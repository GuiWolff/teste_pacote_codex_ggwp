# Resumo — Slice 4/4: Composição e validação final

## Resultado

Composição final parcialmente implementada, porém a validação obrigatória falhou. Conforme a política do slice, não houve correção na mesma execução e foi criada uma rodada de correção isolada.

## Implementação realizada

- `lib/main.dart` agora compõe a aplicação com tema Material, `SharedPreferencesAsync`, `SharedPreferencesEnderecoStorageRepository`, `http.Client` e `ViaCepHttpRepository`.
- `MyApp` é o dono exclusivo do `http.Client` criado internamente e o fecha em `dispose`; repositories e dependências injetadas externamente não são descartados.
- A entrada da aplicação passou a ser `HomePage`, com repositories injetados.
- Foram removidos `MyHomePage`, `_counter`, `_incrementCounter` e o fluxo visual do contador.
- `test/widget_test.dart` foi substituído por teste determinístico da entrada da Home, com storage e ViaCEP falsos, sem plugin ou rede reais.
- Os contratos `lib/features/home/presentation/pages/home_page-contrato.md` e `lib/features/home/presentation/pages/endereco_form_page-contrato.md` foram revisados para registrar a composição e a propriedade do client.

## Continuidade confirmada

- Os resumos dos slices 1, 2 e 3 existem e foram lidos.
- Eles registram testes criados sem execução.
- Os contratos de `HomePage` e `EnderecoFormPage` existem e foram atualizados nesta etapa.

## Ciclo de vida inventariado

- `http.Client`: criado por `MyApp` apenas quando `ViaCepRepository` não é injetado; fechado por `MyApp.dispose`.
- Storage e ViaCEP injetados: pertencem ao chamador e não são descartados pelo app ou pelas páginas.
- `HomeViewModel`: criado, escutado e descartado por `HomePage`; resultados tardios são invalidados por versão.
- `EnderecoFormViewModel`: criado, escutado e descartado por `EnderecoFormPage`; consultas são invalidadas por geração e no descarte.
- Sete `TextEditingController`s: criados e descartados por `EnderecoFormPage`.
- Futures: leitura, gravação, navegação e consulta são não canceláveis; a UI usa `mounted` após `await`, e as ViewModels impedem notificações pós-descarte.

## Validações

| Comando | Resultado | Evidência |
| --- | --- | --- |
| `flutter analyze` | falho | 10 erros `referenced_before_declaration` e 2 infos de lint em helpers `_app` declarados depois dos usos em `test/features/home/presentation/pages/endereco_form_page_test.dart` e `test/features/home/presentation/pages/home_page_test.dart`. |
| `flutter test` | não verificável | Não executado: a política do slice exige parar após a falha de validação e criar correção isolada. |
| Buscas `rg` de auditoria | não verificável | Não executadas: interrompidas pela mesma política de falha. |

## Pendência e correção criada

- Executar exclusivamente `.codex/prompts/home/home-26-07-23-1-correcao_1-parte_1.md` em novo processo isolado.
- A correção deve reorganizar os helpers de app dos dois testes de páginas, registrar a busca por ocorrências semelhantes e repetir `flutter analyze`, `flutter test` e as buscas de auditoria.
- Nenhum teste, análise, contrato ou código do produto foi corrigido após a falha nesta execução.
