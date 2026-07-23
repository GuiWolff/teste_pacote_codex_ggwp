---
name: codex-ggwp-rule-manager
description: Governança para criar, alterar ou revisar regras persistentes e carregamento dinâmico do projeto teste_pacote_codex_ggwp. Use ao editar AGENTS.md, .codex/rules/RULE.md, skills, referências ou ao decidir onde uma regra deve viver sem conflito ou duplicidade.
---

# Codex GGWP Rule Manager

## Fontes de regra

- `AGENTS.md`: idioma, regras críticas e gatilhos de carregamento sob demanda.
- `.codex/rules/RULE.md`: regras gerais para mudanças no projeto.
- `.codex/skills/*/SKILL.md`: fluxos específicos de domínio ou tarefa.
- `.codex/skills/*/references/*.md`: detalhes extensos carregados somente quando necessários.

## Fluxo

1. Ler `AGENTS.md` e `.codex/rules/RULE.md`.
2. Para regras Dart/Flutter, ler `.codex/skills/codex-ggwp-flutter-dev/SKILL.md` e as skills especializadas aplicáveis.
3. Procurar regras relacionadas com `rg` antes de editar.
4. Escolher o menor escopo suficiente: regra global em `AGENTS.md`, regra geral em `RULE.md`, fluxo em skill e detalhe em referência.
5. Validar conflito, duplicidade, evidência local e clareza da obrigação.
6. Fazer a menor edição coerente e atualizar referências cruzadas e metadados.
7. Revisar o diff ou, sem Git, comparar o inventário e validar whitespace, encoding e links internos.

## Critérios de rejeição

Não adicionar regra que:

- contradiga instrução existente sem autorização explícita;
- repita conteúdo sem acrescentar escopo ou precisão;
- use termos vagos sem critério verificável;
- imponha biblioteca, componente, caminho ou API inexistente;
- descreva a arquitetura-alvo como já implementada;
- aumente `AGENTS.md` com detalhe carregável sob demanda.

## Skills

- Manter no frontmatter somente `name` e `description`.
- Manter pasta e `name` iguais, em minúsculas, dígitos e hífens.
- Atualizar `agents/openai.yaml` quando nome, gatilho ou objetivo mudar.
- Não excluir nem mover skill sem autorização explícita.
- Validar cada skill alterada com `quick_validate.py`.

## Validação

- Usar `git diff --check` quando houver repositório Git; caso contrário, verificar whitespace nos arquivos alterados.
- Validar YAML, UTF-8 sem BOM, LF e referências cruzadas.
- Não rodar `flutter analyze` por mudanças apenas documentais.
