---
name: planejar
description: Analisar uma tarefa e preparar um planejamento executável, com prompt mestre, slices sequenciais, resumos, contratos, perfis de modelo e controles de qualidade, sem implementar nem iniciar a orquestração. Use quando o usuário invocar $planejar, pedir somente o planejamento, solicitar prompts ou slices prontos para execução posterior, ou quiser separar a preparação da execução técnica.
---

# Planejar

## Objetivo

Transformar uma necessidade em um planejamento completo que possa ser executado posteriormente por `$executar`.

Atuar somente como planejador nesta sessão. Não implementar código do produto, não iniciar `.codex/orquestrador.md` e não executar prompts ou slices gerados.

## Entrada

Obter `[NOME_DA_PASTA]` e a descrição da tarefa.

Se algum item não estiver claro, perguntar somente:

```txt
1. [NOME_DA_PASTA]
2. Qual tarefa deseja realizar e em qual parte do projeto?
```

Não perguntar se deve executar. A invocação de `$planejar` significa obrigatoriamente preparar e parar.

## Fontes e precedência

1. Seguir `AGENTS.md` e `.codex/rules/RULE.md`.
2. Ler `.codex/modelos-tarefas.json` antes de classificar qualquer execução.
3. Ler e seguir integralmente `.codex/base-prompt-tarefas.md` antes de gerar artefatos.
4. Carregar as skills de domínio exigidas pelo `AGENTS.md` e pelo escopo da tarefa.
5. Parar e reportar qualquer conflito entre o pedido, as evidências locais e as fontes oficiais.

Não carregar `.codex/orquestrador.md`: essa fonte pertence à skill `$executar`.

## Processo

1. Validar a entrada obrigatória.
2. Analisar o estado real do projeto em torno da tarefa atual.
3. Gerar com `.codex/base-prompt-tarefas.md`:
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
   - busca por ocorrências semelhantes em correções de defeito;
   - auditoria final exigida para risco médio ou alto.
4. Validar que o prompt mestre e todos os artefatos referenciados existem e são coerentes entre si.
5. Adicionar ao resumo geral uma seção final `Handoff para $executar` com exatamente:
   - `status_planejamento: pronto_para_execucao`;
   - `gerado_por: $planejar`;
   - caminho relativo exato do prompt mestre;
   - lista ordenada dos slices ou indicação `sem_slices`;
   - classificação de risco;
   - perfis de modelo previstos;
   - validações e auditoria esperadas;
   - decisões ou bloqueios pendentes.
6. Se existir decisão pendente que impeça execução segura, usar `status_planejamento: bloqueado`, explicar a decisão necessária e não declarar o plano pronto.
7. Informar os arquivos criados, o caminho do prompt mestre e o status do handoff.
8. Encerrar sem chamar `$executar` e sem iniciar processo `codex exec`.

## Contrato de saída

Salvar os artefatos em:

```txt
.codex/prompts/[NOME_DA_PASTA]/
├── [NOME_DO_SCRIPT]-analise.md
├── [NOME_DO_SCRIPT].md
├── [NOME_DO_SCRIPT]-parte_N.md   # quando houver slices
└── [NOME_DO_SCRIPT]-resumo.md
```

O resumo geral é o contrato de passagem entre `$planejar` e `$executar`. Não indicar `pronto_para_execucao` quando faltar artefato, perfil válido, critério observável, intenção definida ou ordem inequívoca.

## Controles obrigatórios

- Definir uma observação concreta e sua forma de verificação para cada execução.
- Registrar comportamento atual, esperado e especificado antes de planejar mudança de comportamento.
- Registrar contradições sem fazer código, teste ou especificação coincidirem silenciosamente.
- Exigir busca por ocorrências equivalentes após correção de defeito.
- Classificar o risco como `baixo`, `médio` ou `alto`.
- Prever auditoria independente final, em novo processo e somente leitura, para risco médio ou alto.
- Selecionar somente perfis existentes em `.codex/modelos-tarefas.json`.

## Bloqueios

Parar e deixar o handoff como `bloqueado` quando:

- a intenção de produto não puder ser inferida com segurança;
- houver contradição não resolvida;
- faltar evidência local para definir escopo, arquitetura ou contrato;
- algum artefato ou perfil obrigatório não puder ser produzido;
- o worktree tornar o planejamento ambíguo.

## Restrições

- Não alterar código, testes, dependências ou configurações do produto.
- Não executar, auditar, corrigir ou retomar tarefas.
- Não iniciar `.codex/orquestrador.md` nem `codex exec`.
- Não fazer `git add` ou commit automaticamente.
- Não sobrescrever planejamentos antigos.
- Não inferir uma nova tarefa a partir de prompts antigos.
- Não declarar que a tarefa técnica foi concluída; somente o planejamento pode ser concluído.
