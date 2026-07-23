# Regras essenciais do projeto

Este arquivo deve permanecer pequeno. Regras detalhadas ficam em `.codex/rules/` e nas skills carregadas sob demanda.

## Idioma, formato e contexto

- Escreva sempre em português do Brasil.
- Preserve acentuação em UTF-8 sem BOM e use LF como quebra de linha.
- Atue como especialista sênior em Dart/Flutter e explique decisões técnicas não óbvias.
- Trate `teste_pacote_codex_ggwp` como o nome técnico do pacote e use imports `package:teste_pacote_codex_ggwp/...` somente quando o arquivo importado existir.

## Carregamento sob demanda

- Antes de alterar código, revisar implementação ou gerar prompt de tarefa, leia `.codex/rules/RULE.md`.
- Antes de planejar, gerar ou executar tarefas, leia `.codex/modelos-tarefas.json` e aplique o perfil correspondente.
- Para criar, alterar ou revisar regras persistentes ou dinâmicas, leia `.codex/skills/codex-ggwp-rule-manager/SKILL.md`.
- Para tarefas Dart/Flutter, UI, arquitetura, estado, testes ou performance, leia `.codex/skills/codex-ggwp-flutter-dev/SKILL.md`.
- Para estado de widget, escolha de gerenciamento de estado ou reconstruções, leia `.codex/skills/codex-ggwp-estado-flutter/SKILL.md`.
- Para `dispose()`, operações assíncronas, streams, timers, listeners ou controllers, leia `.codex/skills/codex-ggwp-ciclo-vida-flutter/SKILL.md`.
- Para enums, layout, models, repositories ou services, leia respectivamente as skills `codex-ggwp-enums`, `codex-ggwp-layout`, `codex-ggwp-modelos`, `codex-ggwp-repositorios` e `codex-ggwp-servicos`.
- Para migração ou adaptação de código externo, leia `.codex/skills/codex-ggwp-migracao/SKILL.md`.
- Para tema, cores, tipografia, superfícies ou mensagens de erro, leia `.codex/skills/codex-ggwp-flutter-dev/references/tema.md`.
- Quando o objetivo invocar `$planejar` ou pedir somente planejamento, siga `.codex/skills/planejar/SKILL.md` e encerre sem implementar ou orquestrar.
- Quando o objetivo invocar `$executar` ou pedir a execução de um planejamento criado por `$planejar`, siga `.codex/skills/executar/SKILL.md`.
- Quando o objetivo invocar `$planejamento-execucao`, citar `.codex/fluxo-tarefas.md` ou pedir planejamento e execução no mesmo fluxo, siga `.codex/skills/planejamento-execucao/SKILL.md`.
- Quando o objetivo invocar `@.codex/update.md` ou pedir atualização incremental deste pacote, siga `.codex/update.md`, preserve arquivos existentes e converta somente os novos artefatos relatados pelo instalador.
- Para tarefas puramente informativas e sem impacto no projeto, não carregue arquivos complementares.
