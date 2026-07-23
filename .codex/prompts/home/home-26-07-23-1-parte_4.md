# Contexto

Você é um desenvolvedor sênior em Dart/Flutter. Este é o slice 4/4 de `.codex/prompts/home/home-26-07-23-1.md` e o único slice original autorizado a executar comandos de teste.

## Perfil de execução

- `perfil_modelo: execucao_padrao`
- Justificativa: compor camadas já implementadas, substituir o template e executar validação acumulada.

## Fontes de verdade

- `AGENTS.md`
- `.codex/rules/RULE.md`
- `.codex/modelos-tarefas.json`
- Todas as skills de domínio e a referência de tema listadas no prompt mestre.
- `.codex/prompts/home/home-26-07-23-1-analise.md`
- `.codex/prompts/home/home-26-07-23-1.md`
- Resumos dos slices 1, 2 e 3.

## Continuidade

- Validar que os três resumos existem, que seus testes foram criados sem execução e que os contratos de tela estão presentes.

## Objetivo

Compor dependências reais, tornar a Home a entrada do app, remover o contador legado, completar testes de fluxo e executar todas as validações.

## Arquivos e composição

- Alterar `lib/main.dart` para configurar tema Material, `http.Client`, repository ViaCEP e repository de storage com `SharedPreferencesAsync`, injetando-os na Home.
- Definir propriedade explícita do `http.Client` e fechá-lo no `dispose` do dono; não fechar clients/repositories injetados cujo dono seja externo.
- Atualizar `test/widget_test.dart` para o novo app com fakes/injeção, sem plugin ou rede reais.
- Criar ou ajustar testes de composição/navegação que ainda faltem.
- Revisar `home_page-contrato.md` e `endereco_form_page-contrato.md` conforme a composição final.
- Remover `MyHomePage`, `_counter`, `_incrementCounter` e o teste `Counter increments smoke test` apenas depois de a nova entrada estar conectada.

## Comportamentos finais obrigatórios

- Carga inicial diferencia carregamento de ausência de endereço.
- `Novo endereço` abre o formulário vazio; `Editar endereço` abre com dados salvos.
- CEP com oito dígitos consulta ViaCEP por `onChanged`.
- Resposta vigente sobrescreve campos mapeados inclusive com vazio, preservando número.
- Resultado antigo ou pós-descarte não altera UI.
- Salvar persiste, fecha o form e atualiza a Home.
- Erros de storage/rede/CEP são controlados e recuperáveis.

## Auditoria arquitetural

- `rg -n "MyHomePage|_counter|_incrementCounter|Counter increments" lib test` deve retornar zero.
- `rg -n "package:http|shared_preferences" lib/features/home/presentation` deve retornar zero.
- `rg -n "TextEditingController|onChanged|dispose\\(|mounted|close\\(" lib/features/home lib/main.dart` deve confirmar ciclo de vida.
- `rg -n "home_page-contrato|endereco_form_page-contrato" .codex/prompts/home lib/features/home` deve confirmar contratos/referências.
- Listar implementações equivalentes encontradas fora da feature; resultado esperado atual: nenhuma.

## Testes e validações finais

1. Executar `flutter analyze`.
2. Executar `flutter test`.
3. Registrar cada comando e resultado como `aprovado`, `falho` ou `não verificável`.
4. Executar as buscas `rg` de auditoria.

## Política obrigatória de falha

- Se `flutter analyze`, `flutter test` ou critério observável falhar, não corrigir nesta execução.
- Registrar comando, erro essencial e arquivos relevantes no resumo.
- Criar um ou mais slices coesos `home-26-07-23-1-correcao_1-parte_N.md`, com `perfil_modelo` apropriado, respectivos resumos esperados e busca por ocorrências semelhantes.
- Listar todos os slices de correção e parar para o orquestrador executá-los em novos processos.

## Ciclo de vida

- No resumo, inventariar client, ViewModels, controllers, Futures, tokens de invalidação, donos, descarte e testes.
- Confirmar que não há `setState`, navegação ou mensagem após `await` sem `mounted` quando aplicável.

## Contratos de tela

- Revisar e atualizar ambos os contratos.
- O resumo deve nomeá-los explicitamente e confirmar aderência ao comportamento final.

## Restrições

- Não executar `dart format` ou variações.
- Não fazer commit, staging ou alterações fora da feature/composição necessária.

## Critério observável

- `flutter analyze` aprovado.
- `flutter test` aprovado.
- Buscas de legado e dependência de presentation aprovadas.
- Fluxo completo coberto por testes determinísticos.

## Resumo obrigatório

Salvar `.codex/prompts/home/home-26-07-23-1-parte_4-resumo.md` com implementação final, arquivos, contratos, ciclo de vida, testes, comandos/resultados, auditoria `rg`, pendências e eventual lista de slices de correção.
