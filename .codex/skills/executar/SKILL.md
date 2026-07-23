---
name: executar
description: Validar e orquestrar um planejamento já criado pela skill $planejar, executando o prompt mestre ou seus slices sequencialmente em processos codex exec isolados, com correções pós-teste e auditoria proporcional ao risco. Use quando o usuário invocar $executar, fornecer um prompt mestre preparado por $planejar, ou pedir para rodar uma tarefa já planejada sem refazer o planejamento.
---

# Executar

## Objetivo

Executar exclusivamente um planejamento concluído pela skill `$planejar`, usando `.codex/orquestrador.md` para coordenar processos isolados.

Atuar somente como orquestrador nesta sessão. Não refazer o planejamento e não implementar diretamente a tarefa técnica.

## Entrada

Obter o caminho do prompt mestre gerado por `$planejar`:

```txt
.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT].md
```

Aceitar o planejamento recém-criado na conversa atual sem nova pergunta somente quando houver um único caminho inequívoco e o arquivo existir. Caso contrário, perguntar apenas:

```txt
Qual é o caminho do prompt mestre gerado por $planejar que devo executar?
```

Não aceitar como entrada arquivos `-analise.md`, `-resumo.md`, `-parte_N.md`, `-auditoria.md` ou uma descrição informal da tarefa.

## Fontes e precedência

1. Seguir `AGENTS.md` e `.codex/rules/RULE.md`.
2. Ler `.codex/modelos-tarefas.json` antes de resolver modelo e esforço.
3. Ler o prompt mestre, o resumo geral e todos os slices referenciados.
4. Ler e seguir integralmente `.codex/orquestrador.md` antes de executar.
5. Carregar as skills de domínio exigidas pelo `AGENTS.md` e pelos prompts executados.
6. Parar e reportar qualquer conflito entre planejamento, arquivos reais e fontes oficiais.

Não carregar `.codex/base-prompt-tarefas.md` para gerar ou reparar o planejamento. Planejamento inválido deve voltar para `$planejar`.

## Gate de prontidão

Antes de iniciar qualquer processo, validar no resumo geral:

- seção `Handoff para $executar`;
- `status_planejamento: pronto_para_execucao`;
- `gerado_por: $planejar`;
- caminho do prompt mestre igual ao arquivo informado;
- slices existentes, completos e ordenados, ou indicação `sem_slices`;
- perfis existentes em `.codex/modelos-tarefas.json`;
- critério observável por execução;
- risco classificado;
- validações e auditoria esperadas;
- ausência de decisão ou bloqueio pendente.

Se qualquer item falhar, não editar os artefatos e não improvisar. Informar o problema e orientar nova chamada a `$planejar` para corrigir o planejamento.

## Processo

1. Resolver e validar o caminho do prompt mestre sem procurar automaticamente o planejamento mais recente no disco.
2. Executar as verificações do gate de prontidão.
3. Passar o prompt mestre validado ao fluxo de `.codex/orquestrador.md`.
4. Executar um novo `codex exec` por prompt mestre sem slices ou por slice:
   - usar `--model` e `model_reasoning_effort` do perfil registrado;
   - abrir uma janela PowerShell visível e nomeada por execução;
   - executar a partir da raiz do projeto;
   - nunca usar `resume`;
   - nunca executar em paralelo;
   - aguardar o término e validar o resumo antes de avançar.
5. Executar sequencialmente as rodadas de correção criadas pelo último slice quando testes falharem.
6. Para risco médio ou alto, executar auditoria independente final em novo `codex exec`, somente leitura sobre código e testes, permitindo criar apenas o relatório de auditoria.
7. Reportar execuções, modelos, esforços, correções, auditoria, validações, contratos, bloqueios e estado final.

## Controles de execução

- Exigir resultado `aprovado`, `falho` ou `não verificável` para cada critério observável.
- Não avançar quando o resumo esperado estiver ausente ou inválido.
- Não resolver silenciosamente contradição entre código, teste e especificação.
- Em correção de defeito, exigir busca registrada por ocorrências semelhantes ou justificativa objetiva de inaplicabilidade.
- Para risco médio ou alto, aceitar somente auditoria com veredito `VERIFICADA` ou `VERIFICADA COM RESSALVAS`.
- Em auditoria `REFUTADA`, não corrigir durante a auditoria; interromper e recomendar a menor nova passagem por `$planejar` e `$executar`.

## Bloqueios

Parar e reportar quando:

- o planejamento não tiver sido gerado por `$planejar` ou não estiver pronto;
- faltar prompt, slice, resumo, perfil, critério observável ou classificação de risco;
- houver contradição de intenção não resolvida;
- não for possível iniciar o processo externo ou a janela PowerShell exigida;
- uma validação falhar sem slices de correção válidos;
- uma correção não registrar a busca por ocorrências semelhantes;
- risco médio ou alto não tiver auditoria com veredito aceitável;
- a sequência de slices ou o worktree ficar ambígua.

Não substituir execução externa indisponível por alteração manual na sessão atual.

## Restrições

- Não criar, reescrever, completar ou ampliar o planejamento.
- Não usar uma descrição de tarefa para gerar novo prompt.
- Não executar dois slices em paralelo.
- Não pular slices, resumos ou rodadas de correção.
- Não usar `codex exec resume` nem reutilizar sessão entre slices.
- Não executar a partir de outra pasta que não seja a raiz do projeto.
- Não fazer `git add` ou commit automaticamente.
- Não reverter alterações existentes do usuário.
- Não permitir que a auditoria altere código, testes, contratos ou prompts existentes.

## Resultado esperado

Executar a sequência registrada pelo planejamento, produzir os resumos obrigatórios e, para risco médio ou alto, o relatório de auditoria independente. A conclusão deve distinguir tarefa concluída, concluída com ressalvas ou bloqueada, sempre com evidências verificáveis.
