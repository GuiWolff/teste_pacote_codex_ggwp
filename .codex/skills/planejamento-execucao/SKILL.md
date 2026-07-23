---
name: planejamento-execucao
description: Planejar, fatiar e executar tarefas completas no mesmo fluxo, com prompts mestres, slices sequenciais, modelos adequados, critérios observáveis, correções pós-teste e auditoria independente. Use quando o usuário invocar $planejamento-execucao ou pedir explicitamente planejamento e execução contínuos. Para somente planejar, use $planejar; para executar um plano já preparado, use $executar.
---

# Planejamento e execução

## Objetivo

Transformar uma necessidade em artefatos de planejamento e, quando solicitado, coordenar sua execução completa:

- usar `.codex/base-prompt-tarefas.md` para gerar análise, prompt mestre, slices e resumo geral;
- usar `.codex/orquestrador.md` para executar cada prompt ou slice em processos `codex exec` separados e sequenciais;
- usar `.codex/modelos-tarefas.json` para selecionar o menor modelo e esforço suficientes para cada etapa.

Atuar somente como gerador e orquestrador nesta sessão. Não implementar diretamente a tarefa técnica antes da execução isolada pelo orquestrador.

Para separar as fases, usar `$planejar` e depois `$executar`. Esta skill permanece como atalho retrocompatível para gerar e executar no mesmo fluxo.

## Entrada

Obter `[NOME_DA_PASTA]`, descrição da tarefa e modo `executar` ou `preparar`.

Se a pasta ou a tarefa não estiver clara, perguntar somente:

```txt
1. [NOME_DA_PASTA]
2. Qual tarefa deseja realizar e em qual parte do projeto?
```

Se a skill tiver sido invocada explicitamente com pasta e tarefa, adotar `executar` como modo padrão, exceto quando o usuário pedir `preparar`, `deixar pronto`, `só criar prompts`, `só fatiar` ou equivalente.

Se a skill não tiver sido invocada explicitamente e o modo não estiver claro, perguntar somente:

```txt
Você quer executar a tarefa completa agora ou apenas deixar os prompts e slices prontos?
```

Não repetir perguntas já respondidas.

## Fontes e precedência

1. Seguir `AGENTS.md` e `.codex/rules/RULE.md`.
2. Ler `.codex/modelos-tarefas.json` antes de planejar ou executar.
3. Ler e seguir integralmente `.codex/base-prompt-tarefas.md` antes de gerar artefatos.
4. Ler e seguir integralmente `.codex/orquestrador.md` antes de executar.
5. Carregar as skills de domínio exigidas pelo `AGENTS.md` e pelo escopo da tarefa.
6. Parar e reportar qualquer conflito entre o pedido, estas instruções e as fontes oficiais.

## Processo

1. Determinar pasta, tarefa e modo.
2. Gerar com `.codex/base-prompt-tarefas.md`:
   - análise;
   - prompt mestre;
   - slices, quando aplicável;
   - resumo geral;
   - contratos de tela necessários;
   - perfil de modelo de cada execução;
   - classificação objetiva de risco;
   - critério observável e forma de verificação por execução;
   - gate de intenção para mudanças de comportamento;
   - tratamento de contradições entre código, teste e especificação;
   - busca por ocorrências semelhantes em correções de defeito.
3. Parar sem executar quando houver falha de geração, conflito ou decisão de produto não inferível com segurança.
4. No modo `preparar`, informar os arquivos criados e o prompt mestre inicial; não chamar o orquestrador.
5. No modo `executar`, passar o prompt mestre recém-criado ao fluxo de `.codex/orquestrador.md`, sem pedir novamente seu caminho.
6. Executar um novo `codex exec` por prompt mestre sem slices ou por slice:
   - usar `--model` e `model_reasoning_effort` do perfil registrado;
   - abrir uma janela PowerShell visível e nomeada por execução;
   - executar a partir da raiz do projeto;
   - nunca usar `resume`;
   - nunca executar em paralelo;
   - aguardar o término e validar o resumo antes de avançar.
7. Executar sequencialmente as rodadas de correção criadas pelo último slice quando testes falharem.
8. Para risco médio ou alto, executar auditoria independente final em novo `codex exec`, somente leitura sobre código e testes, permitindo criar apenas o relatório de auditoria.
9. Reportar arquivos gerados, execuções, modelos, esforços, correções, auditoria, validações, contratos, bloqueios e estado final.

## Controles obrigatórios de qualidade

### Critério observável de conclusão

- Exigir uma observação concreta e a forma de verificá-la para cada prompt mestre sem slices e cada slice.
- Usar apenas validações permitidas na etapa; não antecipar no slice intermediário testes reservados ao último slice.
- Registrar no resumo a verificação executada e o resultado `aprovado`, `falho` ou `não verificável`.
- Não aceitar “deve funcionar”, “parece correto” ou inferências equivalentes como evidência.

### Gate de intenção

Antes de alterar comportamento, registrar:

- o comportamento atual do código;
- o comportamento esperado pela tarefa ou pelos testes;
- o comportamento determinado pela especificação, contrato, documentação ou instrução explícita do usuário.

Prosseguir somente quando a intenção estiver suficientemente definida. Parar se faltar uma decisão de produto que não possa ser inferida com segurança.

### Contradições

- Tratar divergências entre código, teste e especificação como achado prioritário.
- Registrar fontes, evidências e decisão recomendada; não fazer uma fonte coincidir silenciosamente com outra.
- Aplicar a precedência: instrução explícita do usuário sobre o comportamento, especificação, testes e comportamento atual do código.
- Parar quando a precedência não resolver a divergência com segurança.

### Ocorrências semelhantes

- Depois de corrigir um defeito, identificar o padrão incorreto e pesquisar ocorrências equivalentes com `rg` ou ferramenta apropriada.
- Registrar comando, quantidade e arquivos encontrados.
- Corrigir somente ocorrências dentro do escopo; listar as demais como pendências.
- Justificar objetivamente quando não houver padrão pesquisável.

### Auditoria independente

Classificar o risco:

- `baixo`: mudança localizada, reversível e sem impacto relevante em comportamento público, estado, ciclo de vida ou arquitetura;
- `médio`: comportamento observável, coordenação entre camadas, produção e testes alterados juntos ou contrato de tela afetado;
- `alto`: migração arquitetural, mudança transversal, autenticação, permissão, concorrência, ciclo de vida, estado reativo ou contrato público relevante.

Para risco médio ou alto:

1. Confrontar resumos com pedido, diff real e validações reproduzíveis.
2. Salvar `.codex/prompts/[NOME_DA_PASTA]/[NOME_DO_SCRIPT]-auditoria.md`.
3. Emitir exatamente `VERIFICADA`, `VERIFICADA COM RESSALVAS` ou `REFUTADA`.
4. Em caso de `REFUTADA`, não concluir nem corrigir durante a auditoria; recomendar a menor nova execução isolada.

## Bloqueios obrigatórios

Parar e reportar quando:

- a sessão geradora/orquestradora tiver alterado diretamente código do produto;
- os artefatos exigidos por `.codex/base-prompt-tarefas.md` não existirem;
- um perfil não existir em `.codex/modelos-tarefas.json` — exceto prompt legado, que usa `execucao_padrao` com fallback registrado;
- faltar critério observável ou resumo válido;
- houver contradição de intenção não resolvida;
- uma correção não registrar busca por ocorrências semelhantes ou justificativa de inaplicabilidade;
- risco médio ou alto não tiver auditoria com veredito aceitável;
- não for possível abrir o processo externo ou a janela PowerShell exigida;
- uma validação obrigatória falhar sem slices de correção válidos;
- o worktree ou a sequência de slices ficar ambígua.

Não substituir uma execução externa indisponível por implementação manual na sessão atual. Nesse caso, deixar os prompts prontos e informar o bloqueio.

## Restrições

- Não pular slices, resumos ou rodadas de correção.
- Não executar dois slices em paralelo.
- Não usar `codex exec resume`.
- Não reutilizar a mesma sessão entre slices.
- Não executar a partir de outra pasta que não seja a raiz do projeto.
- Não fazer `git add` ou commit automaticamente.
- Não reverter alterações existentes do usuário.
- Não permitir que a auditoria altere código, testes, contratos ou prompts existentes.

## Resultado esperado

No modo `preparar`, criar `.codex/prompts/[NOME_DA_PASTA]/` com análise, prompt mestre, slices quando necessários, resumo geral e contratos aplicáveis.

No modo `executar`, gerar os mesmos artefatos, executar a sequência isolada e, para risco médio ou alto, produzir o relatório de auditoria independente.
