---
name: codex-ggwp-enums
description: Orientação local para criar, alterar ou revisar enums Dart no projeto teste_pacote_codex_ggwp. Use quando uma tarefa introduzir estados finitos, valores serializados, rótulos de exibição ou conversão segura entre enum e contrato externo.
---

# Codex GGWP Enums

## Contexto

O projeto ainda não possui enums próprios nem um padrão local de `descricao`, `valor` ou conversão. Não imponha formatos herdados de outros projetos.

## Fluxo

1. Ler `.codex/rules/RULE.md`, a skill Flutter geral e o código consumidor.
2. Confirmar se o conjunto de valores é realmente fechado e se um enum melhora o contrato.
3. Identificar valores externos reais antes de definir serialização.
4. Seguir o estilo do código próximo quando um padrão local já tiver surgido.
5. Adicionar testes para conversão, fallback ou comportamento relevante.

## Regras

- Usar `PascalCase` para o tipo e `lowerCamelCase` para membros.
- Não persistir `index`; sua estabilidade depende da ordem dos membros.
- Não usar `name` como contrato externo sem decisão explícita e teste.
- Manter rótulo de UI separado do valor serializado quando tiverem responsabilidades distintas.
- Tornar fallback de parse explícito: valor padrão justificado, retorno anulável ou erro controlado.
- Preferir `switch` exaustivo quando cada membro exigir comportamento próprio.
- Não adicionar prefixo `E`, getters `descricao`/`valor` ou método `convertStringTo...` apenas por tradição herdada.

## Validação

- Rodar `dart format` nos arquivos Dart alterados.
- Rodar `flutter analyze` e os testes específicos relacionados.
